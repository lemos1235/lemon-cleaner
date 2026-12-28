//
//  LMDuplicateScanViewController.m
//  LemonDuplicateFile
//
//  Created by tencent on 2018/8/21.
//  Copyright © 2018年 tencent. All rights reserved.
//

#import "LMDuplicateScanViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import "LMDuplicateWindowController.h"
#import <Masonry/Masonry.h>
#import "QMDuplicateFiles.h"
#import "LMDuplicateScanResultViewController.h"
#import "LMDuplicateFileNotFoundViewController.h"
#import <QMUICommon/QMProgressView.h>
#import <QMUICommon/LMViewHelper.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMUICommon/LMBorderButton.h>
#import <QMCoreFunction/QMFileClassification.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import "McDuplicateFilesDelegate.h"
#import "QMDuplicateItemManager.h"
#import <QMUICommon/LMAppThemeHelper.h>

@interface LMDuplicateScanViewController () <McDuplicateFilesDelegate> {
    QMDuplicateFiles *_duplicateFilesScan;
//    LMDuplicateResultViewController *resultViewController;
    NSArray *_resultArray;
    BOOL _interrupt;
    CFAbsoluteTime lastUpdateTime;
    CFAbsoluteTime scanStartTime;
    
    NSString *compareString;   //为了保证做动画的三个点保持不动
    BOOL     compareReMargin;  // 重新做一次布局

}

@property(strong, nonatomic) QMProgressView *scanProgressView;
@property(strong, nonatomic) NSTextField *scanProgressTextField;


@end

@implementation LMDuplicateScanViewController


- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self startScan];
    scanStartTime = CFAbsoluteTimeGetCurrent();
}

- (void)loadView {
    NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
    self.view = view;
}

- (void)setupViews {
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconDuplicate
                                                          title:NSLocalizedStringFromTableInBundle(@"LMDuplicateScanViewController_setupTextViews_titleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:nil];
    self.scanProgressTextField = page.descLabel;
    self.scanProgressView = [page addProgressView];
    [page addSecondaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMDuplicateScanViewController_setupTextViews_cancelButton_2", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(cancelButtonClick)];
    [page showInView:self.view];
}

- (void)startScan {
    _duplicateFilesScan = [[QMDuplicateFiles alloc] init];
    [_duplicateFilesScan start:self path:_pathArray excludeArray:nil];
    [self.scanProgressView setValue:0.0];

}

// 外部调用停止 scan
- (void)stopScan{
    _interrupt = YES;
}

// MARK: button action
- (void)cancelButtonClick {
    _interrupt = YES;
    
    CFTimeInterval now = CFAbsoluteTimeGetCurrent();
    CFTimeInterval timeOffset = now - scanStartTime;
    if(timeOffset > 1 * 60 * 60 ){ // 1小时
        timeOffset = -1;
    }
}

//设置进度显示 BOOL 表示是否中断 特别注意
- (BOOL)progressRate:(float)value progressStr:(NSString *)path {

//    NSLog(@"DuplicateFile progressRate->rate : %f, path:%@", value, path);
    dispatch_async(dispatch_get_main_queue(), ^{
    

        if (path) {
            
            if ([path isKindOfClass:NSString.class] && path.length > 0) {
                self.scanProgressTextField.stringValue = path;
            }
        }
    
        //防止进度条更新频率过高
        CFAbsoluteTime timeInSeconds = CFAbsoluteTimeGetCurrent();
        if(timeInSeconds - self->lastUpdateTime > 0.10){
            [self.scanProgressView setValue:(value)];
            self->lastUpdateTime = timeInSeconds;
        }
        
     
    });
    return _interrupt;
}

- (void)addDuplicateFileRecord:(NSArray *)pathArray totalSize:(uint64_t)size {

    if(self.windowController){
        [self.windowController.itemManager addDuplicateItem:pathArray
                                              fileSize:size];
    }

}

- (void)duplicateFileSearchEnd {

    dispatch_async(dispatch_get_main_queue(), ^{
        
        LMDuplicateWindowController *windowController = self.view.window.windowController;
        if(windowController){
            self->_resultArray = [windowController.itemManager duplicateArrayWithType:QMFileTypeAll];
        }
        [self toResultViewController];
    });
}

- (void)toResultViewController {
    if (_resultArray.count == 0) {
        LMDuplicateFileNotFoundViewController *controller = [[LMDuplicateFileNotFoundViewController alloc] init];
        controller.isScanCancel = _interrupt;
        self.view.window.contentViewController = controller;
    } else {
        LMDuplicateScanResultViewController *resultViewController = [[LMDuplicateScanResultViewController alloc] init];
        resultViewController.resultArray = _resultArray;
        self.view.window.contentViewController = resultViewController;
    }
}

- (BOOL)cancelScan{
    return _interrupt;
}


@end
