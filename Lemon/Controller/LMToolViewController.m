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
#import <QMCoreFunction/NSColor+Extension.h>
#import <QMCoreFunction/NSBundle+LMLanguage.h>
#import <QMUICommon/QMBaseWindowController.h>
#import <QMUICommon/FullDiskAccessPermissionViewController.h>

static const CGFloat kPanelMargin = 28;
static const CGFloat kCardSpacing = 10;

@interface LMToolViewController () <QMWindowDelegate>
@end

@implementation LMToolViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 617, 618)];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSNotificationCenter *center = [NSNotificationCenter defaultCenter];
    [center addObserver:self selector:@selector(showExperienceTool:) name:SHOW_EXPERIENCE_TOOL object:nil];
    [self setupCards];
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

// 工具的 SF Symbols 图标和底色，以 className 为 key
- (LMToolCardView *)cardForTool:(ToolModel *)tool {
    NSDictionary<NSString *, NSArray *> *styles = @{
        @"McBigFileWndController" : @[@"shippingbox.fill", @0x3B82F6],
        @"LMDuplicateWindowController" : @[@"doc.on.doc.fill", @0x8B5CF6],
        @"LMPhotoCleanerWndController" : @[@"photo.fill.on.rectangle.fill", @0xEC5A8D],
        @"PrivacyWindowController" : @[@"hand.raised.fill", @0x14B8A6],
        @"McSpaceAnalyseWndController" : @[@"internaldrive.fill", @0xF59E0B],
    };
    NSArray *style = styles[tool.className] ?: @[@"wrench.and.screwdriver.fill", @0x6B7280];
    return [[LMToolCardView alloc] initWithToolModel:tool symbolName:style[0] color:[NSColor colorWithHex:[style[1] unsignedIntValue]]];
}

// 标题下方每个工具一行，平分剩余高度
- (void)setupCards {
    NSBox *background = [[NSBox alloc] init];
    background.boxType = NSBoxCustom;
    background.borderWidth = 0;
    background.fillColor = [NSColor colorNamed:@"tool_panel_bg_color"];
    [self.view addSubview:background];
    [background mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    NSTextField *titleLabel = [NSTextField labelWithString:NSLocalizedString(@"工具", nil)];
    titleLabel.font = [NSFont systemFontOfSize:20 weight:NSFontWeightSemibold];
    [self.view addSubview:titleLabel];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(self.view).offset(kPanelMargin);
    }];

    LMToolCardView *previous = nil;
    for (ToolModel *tool in [self loadTools]) {
        LMToolCardView *card = [self cardForTool:tool];
        card.target = self;
        card.action = @selector(clickCard:);
        [self.view addSubview:card];
        [card mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.view).offset(kPanelMargin);
            make.right.equalTo(self.view).offset(-kPanelMargin);
            if (previous) {
                make.top.equalTo(previous.mas_bottom).offset(kCardSpacing);
                make.height.equalTo(previous);
            } else {
                make.top.equalTo(titleLabel.mas_bottom).offset(16);
            }
        }];
        previous = card;
    }
    [previous mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view).offset(-kPanelMargin);
    }];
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
