//
//  LMBigMainViewController.m
//  LemonBigOldFile
//
//  
//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMBigMainViewController.h"
#import "QMLargeOldScanner.h"
#import "QMLargeOldManager.h"
#import "McBigFileWndController.h"
#import <QMUICommon/LMToolPageView.h>
#import <QMCoreFunction/NSString+Extension.h>
#import <QMCoreFunction/McCoreFunction.h>
#import <QMUICommon/FullDiskAccessPermissionViewController.h>
#import <QMCoreFunction/QMShellExcuteHelper.h>

#ifdef DEBUG
//#define kScanPath   [NSString stringWithFormat:@"/Users/%@/Downloads", NSUserName()]
//#define kScanPath   [NSString stringWithFormat:@"%@/Desktop", NSHomeDirectory()]
#else
#endif

@interface LMBigMainViewController ()<QMLargeOldScannerDelegate>
{
    BOOL _isStopScan;
    BOOL _scanEnd;
    CFAbsoluteTime _startScanTime;
    
    NSInteger _loopCount;
    NSTimer * _scanProgressTime;
    NSTimer * _scanPathTime;
    NSString * _scanPath;
    QMLargeOldScanner * _largeOldScanner;
}

@property (nonatomic, strong) LMToolPageView *startView;
@property (nonatomic, strong) LMToolPageView *noResultView;
@property (nonatomic, strong) LMToolPageView *scanView;
@property (nonatomic, strong) QMProgressView *scanProgressView;

@end

@implementation LMBigMainViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.startView = [[LMToolPageView alloc] initWithIcon:LMToolIconBigFile
                                                    title:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_mainVIewTitleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                     desc:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_mainViewDescLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")];
    [self.startView addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_mainViewBtn_2", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(startScanAction:)];

    self.scanView = [[LMToolPageView alloc] initWithIcon:LMToolIconBigFile
                                                   title:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_scanTitleLabel_3", nil, [NSBundle bundleForClass:[self class]], @"")
                                                    desc:nil];
    self.scanProgressView = [self.scanView addProgressView];
    [self.scanView addSecondaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_cancelBtn_4", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(cancelScanAction:)];

    self.noResultView = [[LMToolPageView alloc] initWithIcon:LMToolIconBigFile
                                                       title:nil
                                                        desc:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_noResultDescLabel_5", nil, [NSBundle bundleForClass:[self class]], @"")];
    [self.noResultView addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_initViewText_scanDoneBtn_6", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(doneAction:)];

    for (LMToolPageView *page in @[self.startView, self.scanView, self.noResultView]) {
        [page showInView:self.view];
    }
    [self showStartView];
}

- (void)showStartView {
    _loopCount = 0;
    [self.scanProgressView setValue:0];
    
    [self.startView setHidden:NO];
    [self.scanView setHidden:YES];
    [self.noResultView setHidden:YES];
}

- (void)showScanningView {
    [self.startView setHidden:YES];
    [self.scanView setHidden:NO];
    [self.noResultView setHidden:YES];
}

- (void)showNoResultView {
    [self.startView setHidden:YES];
    [self.scanView setHidden:YES];
    [self.noResultView setHidden:NO];
    if(_isStopScan) {
        self.noResultView.titleLabel.stringValue = NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_showNoResultView__noResultTitleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"");
    } else {
        self.noResultView.titleLabel.stringValue = NSLocalizedStringFromTableInBundle(@"LMBigMainViewController_showNoResultView__noResultTitleLabel_2", nil, [NSBundle bundleForClass:[self class]], @"");
    }
}

- (void)_updateProgressValue
{
    if (_loopCount > 50 || self.scanProgressView.value > 0.5)
    {
        [_scanProgressTime invalidate];
        _scanProgressTime = nil;
        return;
    }
    
    if (_loopCount % 10 == 0 && _loopCount != 0)
    {
        [_scanProgressTime setFireDate:[NSDate dateWithTimeIntervalSinceNow:5]];
    }
    
    float value = 0.01 * _loopCount;
    if (self.scanProgressView.value < value)
    {
        self.scanProgressView.value = value;
    }
    _loopCount++;
}

- (void)_updateScanPath
{
    if (!_scanPath)
        return;
    [self.scanView.descLabel setStringValue:_scanPath];
}

#pragma mark-
#pragma mark user action

- (void)startScanAction:(id)sender {
    
    
    [self showScanningView];
    _isStopScan = NO;
    _scanEnd = NO;
    _startScanTime = CFAbsoluteTimeGetCurrent();
    _scanPath = [NSString stringWithFormat:@"%@", NSHomeDirectory()];

    [[QMLargeOldManager sharedManager] removeAllResult];
    _largeOldScanner = [[QMLargeOldScanner alloc] init];
    [_largeOldScanner start:self
                       path:_scanPath
               excludeArray:nil];

    _scanProgressTime = [NSTimer scheduledTimerWithTimeInterval:0.2
                                                         target:self
                                                       selector:@selector(_updateProgressValue)
                                                       userInfo:nil
                                                        repeats:YES];
    _scanPathTime = [NSTimer scheduledTimerWithTimeInterval:0.2
                                                     target:self
                                                   selector:@selector(_updateScanPath)
                                                   userInfo:nil
                                                    repeats:YES];
}

- (void)cancelScanAction:(id)sender {
    _isStopScan = YES;
    CFAbsoluteTime curTime = CFAbsoluteTimeGetCurrent();
    int costTimeSeconds = curTime - _startScanTime;
    
    [_largeOldScanner stopScan];
    NSRunLoop *curLoop = [NSRunLoop currentRunLoop];
    while (!_scanEnd)
    {
        [curLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate distantFuture]];
        usleep(1000 * 10);
    }
}

- (void)doneAction:(id)sender {
    [self showStartView];
}

#pragma mark-
#pragma mark Big File delegate

- (void)largeOldFileSearchEnd {
    NSLog(@"largeOldFileSearchEnd");
    _scanEnd = YES;
    
//    CFAbsoluteTime curTime = CFAbsoluteTimeGetCurrent();
//    if (curTime - _startScanTime < 1.5 && !_isStopScan)
//    {
//        [NSThread sleepForTimeInterval:(1.5 - (curTime - _startScanTime))];
//    }
    QMLargeOldManager * largeOldManager = [QMLargeOldManager sharedManager];
    NSArray * array = [_largeOldScanner resultWithType:QMLargeOldOnlyFile fileSize:0];
    for (QMLargeOldItem * item in array)
    {
        //保存在云盘上的文件可能本地不占用磁盘空间，需要根据磁盘空间大小过滤一下
        if ([item.filePath containsString:@"OneDrive"] || [item.filePath containsString:@"Dropbox"]) {
            // 文件名可能来自他人共享的文件夹，必须作为独立参数传入，不能拼进 shell 命令
            NSString *result = [QMShellExcuteHelper executeLaunchPath:@"/usr/bin/du" arguments:@[@"-m", item.filePath]];
            NSLog(@"%s, filePath = %@,result = %@", __FUNCTION__, item.filePath, result);
            NSArray<NSString *> *array = [result componentsSeparatedByString:@"\t"];
            if (array.count > 0) {
                if(array[0].intValue < 50) {
                    continue;
                }
            }

        }
        [largeOldManager addLargeOldItem:item.filePath
                                fileSize:item.fileSize
                              accessTime:item.lastAccessTime];
    }
    
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong __typeof(self) strongSelf = weakSelf;
        if(strongSelf) {
            [strongSelf->_scanPathTime invalidate];
            strongSelf->_scanPathTime = nil;
            [strongSelf->_scanProgressTime invalidate];
            strongSelf->_scanProgressTime = nil;
            
            // 关闭动画
            //[_scanAnimationView stopAnimation];
            if ([array count] == 0)
            {
                [strongSelf showNoResultView];
            }
            else
            {
                [strongSelf.view.window.windowController showResultView];
            }
        }
    });
}

- (BOOL)progressRate:(float)value path:(NSString *)path {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong __typeof(self) strongSelf = weakSelf;
        if(strongSelf) {
            if (value != 0)
            {
                strongSelf.scanProgressView.value = value;
            }
            if (path)
                strongSelf->_scanPath = path;
        }
    });
    return _isStopScan;
}

#pragma mark-
#pragma mark window event

- (void)windowWillClose:(NSNotification *)notification {
    NSLog(@"windowWillClose main view controller");
    [_largeOldScanner stopScan];
}

@end
