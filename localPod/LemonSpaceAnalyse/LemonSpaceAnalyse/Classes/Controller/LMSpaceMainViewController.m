//
//  LMSpaceMainViewController.m
//  LemonSpaceAnalyse
//
//  
//

#import "LMSpaceMainViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <Masonry/Masonry.h>
#import "LMFileScanManager.h"
#import "McSpaceAnalyseWndController.h"
#import "QMProgressView.h"
#import "LMItem.h"
#import <QMUICommon/LMBorderButton.h>
#import "NSColor+Extension.h"
#import "LMThemeManager.h"
#import <QMCoreFunction/LMBookMark.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import <QMCoreFunction/NSString+Extension.h>
#import <QMCoreFunction/QMFullDiskAccessManager.h>

#define kSpaceStartPath @"/"///Users/lemon/Downloads

@interface LMSpaceMainViewController ()<LMFileScanManagerDelegate,NSOpenSavePanelDelegate>


@property (nonatomic, strong) LMToolPageView *startView;
@property (nonatomic, strong) LMToolPageView *scanView;
@property (nonatomic, strong) QMProgressView *scanViewProgressView;

@property(nonatomic, strong) LMFileScanManager *scanManager;
@property(nonatomic, assign) BOOL isRestart;

@end

@implementation LMSpaceMainViewController

- (instancetype)init {
    self = [super init];
    if (self) {
        _scanManager = [[LMFileScanManager alloc] init];
        _scanManager.delegate = self;
        _isRestart = NO;

    }
    return self;
}

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 1056, 640)];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    self.startView = [[LMToolPageView alloc] initWithIcon:LMToolIconDisk
                                                    title:NSLocalizedStringFromTableInBundle(@"Disk Analyzer", nil, [NSBundle bundleForClass:[self class]], @"")
                                                     desc:NSLocalizedStringFromTableInBundle(@"Visually analyze file occupancy and explore storage conditions", nil, [NSBundle bundleForClass:[self class]], @"")];
    [self.startView addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"Start", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(startScanBtn:)];

    self.scanView = [[LMToolPageView alloc] initWithIcon:LMToolIconDisk
                                                   title:NSLocalizedStringFromTableInBundle(@"Scanning Macintosh HD", nil, [NSBundle bundleForClass:[self class]], @"")
                                                    desc:nil];
    self.scanViewProgressView = [self.scanView addProgressView];
    [self.scanView addSecondaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"Cancel", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(cancelScanBtn:)];

    [self.startView showInView:self.view];
    [self.scanView showInView:self.view];
    [self showStartView];
}

- (BOOL)scanning {
    return !self.scanView.hidden;
}

- (void)showStartView {
    [self.startView setHidden:NO];
    [self.scanView setHidden:YES];

}

- (void)restartScan {
    self.isRestart = YES;
    [self.scanManager startWithRootPath:kSpaceStartPath];///Users/lemon/Downloads
    [self showScanView];
}

- (void)showScanView {
    [self.startView setHidden:YES];
    [self.scanView setHidden:NO];
}

- (void)enterResultView {
    LMItem *topItem = self.scanManager.topItem;
    self.scanManager.topItem = nil;

    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong __typeof(self) strongSelf = weakSelf;
        if(strongSelf) {
            [strongSelf.view.window.windowController showResultView];
            if ([strongSelf.delegete respondsToSelector:@selector(spaceMainViewControllerEnd:)]) {
                [strongSelf.delegete spaceMainViewControllerEnd:topItem];
            }
        }
    });
}

- (void)SpaceMainWindowShouldClose{
    NSAlert *alert = [NSAlert new];
    [alert addButtonWithTitle:NSLocalizedStringFromTableInBundle(@"Continue", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert addButtonWithTitle:NSLocalizedStringFromTableInBundle(@"Stop", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert setMessageText:NSLocalizedStringFromTableInBundle(@"Stop the scanning？", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert setInformativeText:NSLocalizedStringFromTableInBundle(@"It will discard all current progress.", nil, [NSBundle bundleForClass:[self class]], @"")];

    [alert beginSheetModalForWindow:[self.view window] completionHandler:^(NSModalResponse returnCode) {
        if (returnCode == 1001) {
            [self.scanManager cancel];
            [[self.view window] close];
        }
    }];
}

#pragma mark - Action

#pragma mark -- panel delegate
-(void)showOpenPanelGetPermission{
    NSString *userPath = @"/";
    
    NSLog(@"userpath = %@", userPath);
    NSOpenPanel *openDlg = [NSOpenPanel openPanel];
    openDlg.allowsMultipleSelection = YES;
    openDlg.canChooseDirectories = YES;
    openDlg.canChooseFiles = YES;
    [openDlg setPrompt:NSLocalizedStringFromTableInBundle(@"Grant access", nil, [NSBundle bundleForClass:[self class]], @"")];
    openDlg.delegate = self;
    openDlg.message = NSLocalizedStringFromTableInBundle(@"Please authorize access to Macintosh HD to continue", nil, [NSBundle bundleForClass:[self class]], @"");
    openDlg.directoryURL = [NSURL URLWithString:userPath];
    __weak __typeof(self) weakSelf = self;
    [openDlg beginSheetModalForWindow:self.view.window completionHandler:^(NSModalResponse result) {
        if(result == NSModalResponseOK){
            NSLog(@"click ok");
            __strong __typeof(weakSelf) strongSelf = weakSelf;
            if (strongSelf) {
                NSArray *urls = [openDlg URLs];
                NSURL *url = [urls objectAtIndex:0];
                NSString *path = [url path];
                NSLog(@"user select complate path = %@ and userPath = %@", path, userPath);
                if ([path isEqualToString:userPath] || [path hasSuffix:userPath]) {
                    NSLog(@"start to save bookmark to defaults");
                    [[LMBookMark defaultShareBookmark] saveBookmarkWithFilePath:userPath];
                }
            }
        }else{
            NSLog(@"click cancel");
        }
    }];
}

#pragma mark -- NSOpenSavePanelDelegate
#pragma mark -- - 获取权限选择方法回调
- (BOOL)panel:(id)sender shouldEnableURL:(NSURL *)url NS_AVAILABLE_MAC(10_6){
    NSLog(@"user select shouldEnableURL = %@", [url path]);
    NSString *userPath = @"/";
    if([[url path] isEqualToString:userPath] || [[url path] hasSuffix:userPath])
        return YES;
    return NO;
}

- (BOOL)panel:(id)sender validateURL:(NSURL *)url error:(NSError **)outError NS_AVAILABLE_MAC(10_6){
    NSLog(@"user select validateURL = %@", [url path]);
    NSString *userPath = @"/";
    if([[url path] isEqualToString:userPath] || [[url path] hasSuffix:userPath])
        return YES;
    return NO;
}
- (void)startScanBtn:(id)sender {
    
    NSString *userPath = @"/";
    BOOL isUserGiveFullPathPermission = [[LMBookMark defaultShareBookmark] accessingSecurityScopedResourceWithFilePath:userPath];
    BOOL fullDiskAccess = [QMFullDiskAccessManager getFullDiskAuthorationStatus] == QMFullDiskAuthorationStatusAuthorized;
    if (isUserGiveFullPathPermission == NO && fullDiskAccess == NO) {
        [self showOpenPanelGetPermission];
        return;
    }
    
    [self.scanManager startWithRootPath:kSpaceStartPath];////Users/lemon/Downloads
    [self showScanView];
}

- (void)cancelScanBtn:(id)sender {
    NSAlert *alert = [NSAlert new];
    [alert addButtonWithTitle:NSLocalizedStringFromTableInBundle(@"Continue", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert addButtonWithTitle:NSLocalizedStringFromTableInBundle(@"Stop", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert setMessageText:NSLocalizedStringFromTableInBundle(@"Stop the scanning？", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert setInformativeText:NSLocalizedStringFromTableInBundle(@"It will discard all current progress.", nil, [NSBundle bundleForClass:[self class]], @"")];
      
    [alert beginSheetModalForWindow:[self.view window] completionHandler:^(NSModalResponse returnCode) {
        if (returnCode == 1001) {
            [self.scanManager cancel];
        }
    }];
}

#pragma mark - LMFileScanManagerDelegate

- (void)progressRate:(float)value progressStr:(NSString *)path {
    float valueNew = value;
    if (value > 1) {
        valueNew = 1;
    }
    value = 0;
    if(path == nil){
        path = @"";
    }
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong __typeof(self) strongSelf = weakSelf;
        if (!strongSelf) {
            return;
        }
        strongSelf.scanViewProgressView.value = valueNew;
        strongSelf.scanView.descLabel.stringValue = path;
    });
}

- (void)end {
    
    if ([self.scanManager isCancel]) {
        __weak typeof(self) weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong __typeof(self) strongSelf = weakSelf;
            if (!strongSelf) {
                return;
            }
            [strongSelf showStartView];
            strongSelf.scanManager.topItem = nil;
            strongSelf.scanManager.isCancel = NO;
        });
        return;
    }
    //计算各文件大小
    self.scanManager.topItem.sizeInBytes = [self.scanManager.topItem calculateSizeInBytesRecursively];
    [self.scanManager.topItem compareChild];
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        __strong __typeof(self) strongSelf = weakSelf;
        if (!strongSelf) {
            return;
        }
        [strongSelf enterResultView];
    });
}

#pragma mark - over

- (void)dealloc {
//    NSLog(@"__%s__",__FUNCTION__);
}

@end
