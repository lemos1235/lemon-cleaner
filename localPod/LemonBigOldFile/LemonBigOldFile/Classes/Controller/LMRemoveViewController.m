//
//  LMCleanViewController.m
//  LemonBigOldFile
//
//  
//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMRemoveViewController.h"
#import "McBigFileWndController.h"
#import "QMProgressView.h"
#import "QMLargeOldManager.h"
#import <QMUICommon/NSFontHelper.h>
#import <QMUICommon/LMToolPageView.h>
#import "NSColor+Extension.h"
#import "NSString+Extension.h"
#import "NSFont+Extension.h"
#import <QMCoreFunction/LMAuthorizationManager.h>

@interface LMRemoveViewController ()<BigFileWndEvent>

@property (nonatomic, strong) LMToolPageView *cleaningView;
@property (nonatomic, strong) LMToolPageView *doneView;
@property (nonatomic, strong) QMProgressView *scanProgressView;

@end

@implementation LMRemoveViewController
{
    UInt64 _removedSize;
}

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.cleaningView = [[LMToolPageView alloc] initWithIcon:LMToolIconBigFile
                                                       title:NSLocalizedStringFromTableInBundle(@"LMRemoveViewController_viewDidLoad_titleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                        desc:nil];
    self.scanProgressView = [self.cleaningView addProgressView];

    self.doneView = [[LMToolPageView alloc] initWithIcon:LMToolIconDone
                                                   title:NSLocalizedStringFromTableInBundle(@"LMRemoveViewController_viewDidLoad_doneTitleTextView_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                    desc:nil];
    [self.doneView addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMRemoveViewController_viewDidLoad_doneBtn_3", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(doneAction:)];

    [self.cleaningView showInView:self.view];
    [self.doneView showInView:self.view];
}

- (void)showCleaningView {
    QMLargeOldManager * itemManager = [QMLargeOldManager sharedManager];
    NSLog(@"showCleaningView itemManager:%@", itemManager);
    NSArray * array = [itemManager needRemoveItem];
    if ([array count] == 0)
        return;
    
//    [self.cleaningView setHidden:NO];
//    [self.doneView setHidden:YES];
    //直接显示完成页面。
    [self.cleaningView setHidden:YES];
    [self.doneView setHidden:NO];
    
    BOOL toTrash = [LMAuthorizationManager checkAuthorizationForFinder];
    [self startRemoveResult:toTrash];
}

-(void)showDoneView {
    [self.cleaningView setHidden:YES];
    [self.doneView setHidden:NO];
    NSString * removedSizeStr = [NSString stringFromDiskSize:_removedSize];
    
    NSString *sizeString = [NSString stringWithFormat:NSLocalizedStringFromTableInBundle(@"LMRemoveViewController_viewDidLoad_removedDescText_2", nil, [NSBundle bundleForClass:[self class]], @""), removedSizeStr];
    NSMutableAttributedString *attrString = [[NSMutableAttributedString alloc] initWithString:sizeString];
    [attrString addAttribute:NSForegroundColorAttributeName value:[NSColor colorWithHex:0x10B27C] range:NSMakeRange(0, removedSizeStr.length)];
    
    //段落样式
    NSMutableParagraphStyle *paragraph = [[NSMutableParagraphStyle alloc]init];
    //对齐方式
    paragraph.alignment = NSTextAlignmentCenter;
    [attrString addAttribute:NSParagraphStyleAttributeName value:paragraph range:NSMakeRange(0, sizeString.length)];
    [self.doneView.descLabel setAttributedStringValue:attrString];
}

- (void)startRemoveResult:(BOOL)toTrash
{
    _removedSize = 0;
    QMLargeOldManager * itemManager = [QMLargeOldManager sharedManager];
    NSArray * array = [itemManager needRemoveItem];
    if ([array count] == 0)
        return;
    for(QMLargeOldResultItem* item in array) {
        _removedSize += item.fileSize;
    }
    
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        // 删除文件
        [itemManager removeResultItem:array toTrash:toTrash block:^(float value, NSString* path) {
            __strong __typeof(weakSelf) strongSelf = weakSelf;
            if(strongSelf) {
                if (value >= strongSelf.scanProgressView.value) {
                    strongSelf.scanProgressView.value = value;
                    strongSelf.cleaningView.descLabel.stringValue = path;
                    NSLog(@"clean file:%@, progress:%f", path, value);
                }
            }
        }];
        dispatch_async(dispatch_get_main_queue(), ^{
            if ([itemManager resultItemArray].count == 0)
            {
                // 全部删除完成
            }
            else
            {
                // 还有剩余文件
            }
            [weakSelf showDoneView];
        });
    });
}

#pragma mark-
#pragma mark user action

- (void)doneAction:(id)sender {
    [self.view.window.windowController showMainView];
}

#pragma mark-
#pragma mark window event

- (void)windowWillClose:(NSNotification *)notification {
    NSLog(@"windowWillClose remove view controller");
    QMLargeOldManager * itemManager = [QMLargeOldManager sharedManager];
    [itemManager stopRemove];
}

@end
