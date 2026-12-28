//
//  LMToolViewController.m
//  Lemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMToolViewController.h"
#import "LMToolCardView.h"
#import <Masonry/Masonry.h>
#import <LemonClener/ToolModel.h>
#import <LemonClener/CleanerCantant.h>
#import <LemonClener/LemonVCModel.h>
#import <QMCoreFunction/LanguageHelper.h>
#import <QMCoreFunction/NSBundle+LMLanguage.h>
#import <QMUICommon/QMBaseWindowController.h>
#import <QMUICommon/FullDiskAccessPermissionViewController.h>

#define SPACE_ANALYSE_CLASS_NAME @"McSpaceAnalyseWndController"

static const CGFloat kPanelMargin = 24;
static const CGFloat kCardSpacing = 12;
static const CGFloat kWideCardHeight = 156;

@interface LMToolViewController () <QMWindowDelegate>
@property (nonatomic, strong) LMToolCardView *spaceCard;
@end

@implementation LMToolViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 617, 618)];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(showExperienceTool:) name:SHOW_EXPERIENCE_TOOL object:nil];
    [center addObserver:self selector:@selector(refreshDiskUsage) name:NSApplicationDidBecomeActiveNotification object:nil];
    [self setupCards];
    [self refreshDiskUsage];
}

#pragma mark - 布局

- (NSArray<ToolModel *> *)loadTools {
    NSBundle *mainBundle = [NSBundle mainBundle];
    NSString *language = [LanguageHelper getCurrentUserLanguage];
    NSString *path = language ? [mainBundle pathForResource:@"ToolConfig" ofType:@"plist" inDirectory:@"" forLocalization:language]
                              : [mainBundle pathForResource:@"ToolConfig" ofType:@"plist"];
    NSMutableArray<ToolModel *> *tools = [NSMutableArray array];
    for (NSDictionary *item in [NSDictionary dictionaryWithContentsOfFile:path].allValues) {
        if ([item isKindOfClass:[NSDictionary class]]) {
            [tools addObject:[[ToolModel alloc] initWithToolId:item[@"toolId"]
                                                   toolPicName:item[@"toolPicName"]
                                                     className:item[@"className"]
                                                      toolName:item[@"toolName"]
                                                      toolDesc:item[@"toolDesc"]
                                                      reportId:[item[@"reportId"] integerValue]]];
        }
    }
    [tools sortUsingComparator:^NSComparisonResult(ToolModel *a, ToolModel *b) {
        return [@(a.toolId.integerValue) compare:@(b.toolId.integerValue)];
    }];
    return tools;
}

// 磁盘空间分析在底部占一整行，其余工具在上方两列平分剩余高度
- (void)setupCards {
    NSMutableArray<LMToolCardView *> *cards = [NSMutableArray array];
    for (ToolModel *tool in [self loadTools]) {
        BOOL wide = [tool.className isEqualToString:SPACE_ANALYSE_CLASS_NAME];
        LMToolCardView *card = [[LMToolCardView alloc] initWithToolModel:tool wide:wide];
        card.target = self;
        card.action = @selector(clickCard:);
        [self.view addSubview:card];
        if (wide) {
            self.spaceCard = card;
        } else {
            [cards addObject:card];
        }
    }

    [self.spaceCard mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view).offset(kPanelMargin);
        make.right.bottom.equalTo(self.view).offset(-kPanelMargin);
        make.height.equalTo(@(kWideCardHeight));
    }];
    [cards enumerateObjectsUsingBlock:^(LMToolCardView *card, NSUInteger index, BOOL *stop) {
        BOOL isLeft = index % 2 == 0;
        [card mas_makeConstraints:^(MASConstraintMaker *make) {
            if (isLeft) {
                make.left.equalTo(self.spaceCard);
            } else {
                make.right.equalTo(self.spaceCard);
            }
            make.width.equalTo(self.spaceCard).multipliedBy(0.5).offset(-kCardSpacing / 2);
            if (index < 2) {
                make.top.equalTo(self.view).offset(kPanelMargin);
            } else {
                make.top.equalTo(cards[index - 2].mas_bottom).offset(kCardSpacing);
            }
            if (index > 0) {
                make.height.equalTo(cards[0]);
            }
            if (index == cards.count - 1) {
                make.bottom.equalTo(self.spaceCard.mas_top).offset(-kCardSpacing);
            }
        }];
    }];
}

- (void)refreshDiskUsage {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        // 与 Finder 口径一致：可用空间包含系统可清除的部分
        NSDictionary *values = [[NSURL fileURLWithPath:NSHomeDirectory()] resourceValuesForKeys:@[NSURLVolumeTotalCapacityKey, NSURLVolumeAvailableCapacityForImportantUsageKey, NSURLVolumeAvailableCapacityKey]
                                                                                          error:NULL];
        long long total = [values[NSURLVolumeTotalCapacityKey] longLongValue];
        long long available = [values[NSURLVolumeAvailableCapacityForImportantUsageKey] longLongValue];
        if (available == 0) {
            // 非 APFS 卷不支持上面的口径，固定返回 0
            available = [values[NSURLVolumeAvailableCapacityKey] longLongValue];
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.spaceCard setUsedBytes:total - available totalBytes:total];
        });
    });
}

#pragma mark - 打开工具

- (void)clickCard:(LMToolCardView *)card {
    NSString *className = card.toolModel.className;
    // 除浏览器隐私外都要读取用户文件，先检查完全磁盘访问权限
    if (![className isEqualToString:@"PrivacyWindowController"]
        && [FullDiskAccessPermissionViewController showFullDiskAccessRequestIfNeededWithParentController:self
                                                                                                   title:NSLocalizedString(@"10.15系统上，Lemon无权限访问废纸篓、桌面等文件夹，需要开启“完全磁盘访问权限”才能扫描并清理垃圾。", nil)
                                                                                              sourceType:SMALL_TOOLS_VIEW]) {
        return;
    }
    [self openToolWithClassName:className];
}

- (void)showExperienceTool:(NSNotification *)noti {
    [self openToolWithClassName:noti.userInfo[EXPERIENCE_TOOL_CLASS_NAME]];
}

- (void)openToolWithClassName:(NSString *)className {
    Class toolClass = NSClassFromString(className);
    if (!toolClass) {
        return;
    }
    NSString *language = [LanguageHelper getCurrentUserLanguage];
    if (language != nil) {
        //hook 小工具多语言
        [NSBundle setLanguage:language bundle:[NSBundle bundleForClass:toolClass]];
    }

    NSMutableDictionary *openedTools = [LemonVCModel shareInstance].toolConMap;
    QMBaseWindowController *controller = openedTools[className];
    if (controller == nil) {
        controller = [[toolClass alloc] init];
        if ([controller isKindOfClass:[QMBaseWindowController class]]) {
            controller.delegate = self;
        }
        openedTools[className] = controller;
    }
    [controller showWindow:self];
    NSRect frame = self.view.window.frame;
    [controller setWindowCenterPositon:CGPointMake(NSMidX(frame), NSMidY(frame))];
}

#pragma mark - QMWindowDelegate

- (void)windowWillDismiss:(NSString *)clsName {
    if (clsName != nil) {
        [[LemonVCModel shareInstance].toolConMap removeObjectForKey:clsName];
    }
}

@end
