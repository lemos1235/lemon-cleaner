//
//  LemonMainWndController.m
//  Lemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LemonMainWndController.h"
#import "LMMainViewController.h"
#import "LMToolViewController.h"
#import <LemonClener/CleanerCantant.h>
#import <LemonClener/LMCleanBigViewController.h>
#import <LemonClener/LMCleanResultViewController.h>
#import <QMUICommon/SharedPrefrenceManager.h>
#import <QMCoreFunction/NSBundle+LMLanguage.h>
#import <QMCoreFunction/LanguageHelper.h>
#import <LemonSpaceAnalyse/McSpaceAnalyseWndController.h>

#define DOCK_ON_OFF_STATE         @"dock_on_off_state"


@interface LemonMainWndController ()<NSWindowDelegate>

//首页：左侧扫描清理 + 右侧小工具
@property (weak) IBOutlet NSView *mainView;
@property (weak) IBOutlet NSView *toolView;
//清理详情和清理结果，占满整个窗口
@property (weak) IBOutlet NSView *bigCleanView;
@property (strong, nonatomic) LMMainViewController *mainViewController;
@property (strong, nonatomic) LMToolViewController *toolViewController;
@property (strong, nonatomic) LMCleanBigViewController *bigCleanViewController;
@property (strong, nonatomic) LMCleanResultViewController *resultViewController;

@end

@implementation LemonMainWndController

- (id)init
{
    static dispatch_once_t onceToken;
    static LemonMainWndController *mainWindow;
    dispatch_once(&onceToken, ^{
        mainWindow = [super initWithWindowNibName:NSStringFromClass(self.class)];
    });
    return mainWindow;
}

- (void)windowDidLoad {
    [super windowDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(showOrCloseBigCleanView:) name:SHOW_OR_CLOSE_BIG_CLEAN_VIEW object:nil];
    [self initData];
    [self initView];
}

-(void)initData{
    NSString *language = [LanguageHelper getCurrentUserLanguage];
    if(language != nil){
        //hook 主清理多语言
        [NSBundle setLanguage:language bundle:[NSBundle bundleForClass:[LMCleanBigViewController class]]];
        [NSBundle setLanguage:language bundle:[NSBundle bundleForClass:[McSpaceAnalyseWndController class]]];
        //hook qmuicommon多语言
        [NSBundle setLanguage:language bundle:[NSBundle bundleForClass:[SharedPrefrenceManager class]]];
    }
    
    self.mainViewController = [[LMMainViewController alloc] init];
    self.toolViewController = [[LMToolViewController alloc] init];
    self.bigCleanViewController = [[LMCleanBigViewController alloc] init];
    self.resultViewController = [[LMCleanResultViewController alloc] init];
}

-(void)initView{
    self.window.movableByWindowBackground = YES;
    self.window.backgroundColor = [NSColor colorNamed:@"main_bg_color"];
    [[self.window standardWindowButton:NSWindowZoomButton] setHidden:YES];
    [self.window center];
    
    [self.bigCleanView addSubview:self.bigCleanViewController.view];
    [self.bigCleanView addSubview:self.resultViewController.view];
    [self.mainView addSubview:self.mainViewController.view];
    [self.toolView addSubview:self.toolViewController.view];
    [self setBigCleanViewVisible:NO];
}

-(void)setBigCleanViewVisible:(BOOL)visible{
    [self.bigCleanView setHidden:!visible];
    [self.mainView setHidden:visible];
    [self.toolView setHidden:visible];
}

-(void)showOrCloseBigCleanView:(NSNotification *)noti{
    NSDictionary *userInfo = noti.userInfo;
    NSString *flag = userInfo[@"flag"];
    if ([flag isEqualToString:CLOSE_BIG_CLEAN_VIEW] || [flag isEqualToString:CLOSE_BIG_RESULT_VIEW]) {
        [self setBigCleanViewVisible:NO];
        [self.mainViewController.scanViewContoller refreshDiskUsage];
        //从详情返回时左侧仍停留在当前进度，需要切换动画；清理完成则直接回到首页
        if ([flag isEqualToString:CLOSE_BIG_CLEAN_VIEW]) {
            [self.mainViewController showAnimate];
        }
        return;
    }
    
    [self setBigCleanViewVisible:YES];
    BOOL isResult = [flag isEqualToString:OPEN_BIG_RESULT_VIEW];
    [self.bigCleanViewController.view setHidden:isResult];
    [self.resultViewController.view setHidden:!isResult];
    if (isResult) {
        [self.resultViewController setResultViewWithCleanFileSize:[userInfo[BIG_RESULT_VIEW_FILE_SIZE] unsignedIntegerValue]
                                                          fileNum:[userInfo[BIG_RESULT_VIEW_FILE_NUMS] unsignedIntegerValue]
                                                        cleanTime:[userInfo[BIG_RESULT_VIEW_TIME] unsignedIntegerValue]];
        [self.resultViewController showAnimate];
        return;
    }
    
    NSString *cleanViewType = userInfo[BIG_CLEAN_VIEW_TYPE];
    if ([cleanViewType isEqualToString:CLEAN_VIEW_TYPE_RESULT] || [cleanViewType isEqualToString:CLEAN_VIEW_TYPE_SCANNING]) {
        [self.bigCleanViewController showScanBigView];
    }else if ([cleanViewType isEqualToString:CLEAN_VIEW_TYPE_NORESULT]){
        [self.bigCleanViewController setNoResultViewWithScanFileNum:[userInfo[BIG_CLEAN_VIEW_FILE_NUMS] unsignedIntegerValue]
                                                           scanTime:[userInfo[BIG_CLEAN_VIEW_TIME] unsignedIntegerValue]];
    }else if ([cleanViewType isEqualToString:CLEAN_VIEW_TYPE_CLEANNING]){
        [self.bigCleanViewController showCleanBigView];
    }
    [self.bigCleanViewController showAnimate];
}

-(void)windowWillClose:(NSNotification *)notification{
    BOOL isDockOn = [SharedPrefrenceManager getBool:DOCK_ON_OFF_STATE];
    if (!isDockOn) {
        [[NSApplication sharedApplication] terminate:self];
    }
}

@end
