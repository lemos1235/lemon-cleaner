//
//  LMDuplicateFileViewController.m
//  LemonDuplicateFile
//
//  Created by tencent on 2018/8/16.
//  Copyright © 2018年 tencent. All rights reserved.
//

#import "LMDuplicateSelectFoldersViewController.h"
#import <Masonry/Masonry.h>
#import "LMDuplicateScanViewController.h"
#import "QMDuplicateFileScanManager.h"
#import <QMUICommon/QMUICommon-umbrella.h>
#import <QMUICommon/LMAppThemeHelper.h>
#import <QMCoreFunction/NSBezierPath+Extension.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import <QMUICommon/LMViewHelper.h>
#import <QMUICommon/LMToolPageView.h>
#import <QMUICommon/LMFolderDropOverlayView.h>
#import <QMUICommon/FullDiskAccessPermissionViewController.h>
#import <QMCoreFunction/QMFullDiskAccessManager.h>
//#import "NSBe"
//#import <QMUICommon/PathSelectViewController.h>

@interface LMDuplicateSelectFoldersViewController () <LMFolderSelectorDelegate, NSDraggingDestination> {
    NSButton *_startScanBtn;
    
    PathSelectViewController *pathSelectViewController;
}

@property (nonatomic, strong) LMFolderDropOverlayView *dragShadowView;
@property  FullDiskAccessPermissionViewController *requestFullDiskAccessViewController;
@end

@implementation LMDuplicateSelectFoldersViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self initView];
}

// viewController
// window.contentViewController -> [NSWindow _contentViewControllerChanged] ->[NSViewController _loadViewIfRequired]  -> [NSViewController loadView] loadView 会自动调用.
// 自动调用 loadView 方法会触发调用 viewDidLoad 方法.


- (void)loadView {
    NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
    view.wantsLayer = true;
    view.layer.backgroundColor = [NSColor whiteColor].CGColor;
    self.view = view;
}

- (void)initView {
    pathSelectViewController = [[PathSelectViewController alloc]init];
    pathSelectViewController.sourceType = 2;    //重复文件
    pathSelectViewController.delegate = self;
    [self addChildViewController:pathSelectViewController];

    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconDuplicate
                                                          title:NSLocalizedStringFromTableInBundle(@"LMDuplicateSelectFoldersViewController_initView__titleLabel_2", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:NSLocalizedStringFromTableInBundle(@"LMDuplicateSelectFoldersViewController_initView__descLabel_3", nil, [NSBundle bundleForClass:[self class]], @"")];
    [page addCardWithView:pathSelectViewController.view size:NSMakeSize(400, 80)];
    _startScanBtn = [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMDuplicateSelectFoldersViewController_initView_1553072147_4", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(startScan)];
    [_startScanBtn setEnabled:NO];
    [page showInView:self.view];

    [self initShadowView];
}

-(void)initShadowView{
    [self.view registerForDraggedTypes:[NSArray arrayWithObjects:NSFilenamesPboardType,nil]];
    [self.view ap_forwardDraggingDestinationTo:self];
    self.dragShadowView = [[LMFolderDropOverlayView alloc] initWithText:NSLocalizedString(@"add_folder_drag_folder_tips", nil)];
    [self.dragShadowView showInView:self.view];
}

- (NSDragOperation)draggingEntered:(id<NSDraggingInfo>)sender{
    NSLog(@"draggingEntered");
    [self.dragShadowView setHidden: NO];
    return NSDragOperationCopy;//添加时会有“+”号
}

- (void)draggingExited:(id<NSDraggingInfo>)sender{
    NSLog(@"draggingExited");
    [self.dragShadowView setHidden: YES];
}

- (BOOL)performDragOperation:(id<NSDraggingInfo>)sender{
    NSLog(@"performDragOperation");
    [self.dragShadowView setHidden: YES];
    NSArray *files = [[sender draggingPasteboard] propertyListForType:NSFilenamesPboardType];
   if([pathSelectViewController addFilePath:files])
       return YES;
    return NO;
}

- (void)draggingEnded:(id<NSDraggingInfo>)sender{
    NSLog(@"draggingEnded");
    [self.dragShadowView setHidden: YES];
}

// MARK: button action
//开始扫描文件
- (void)startScan {
    
    NSArray *choosePaths = [pathSelectViewController getChoosePaths];

    if (choosePaths == nil || choosePaths.count == 0) {
        return;
    }
    
    LMDuplicateScanViewController *scanController = [[LMDuplicateScanViewController alloc] init];
    scanController.windowController = self.view.window.windowController;
    scanController.pathArray = choosePaths;
    self.view.window.contentViewController = scanController;
}

- (void)duplicateChoosePathChanged:(NSString *)path isRemove:(BOOL)remove {
    [_startScanBtn setEnabled:[[pathSelectViewController getChoosePaths] count] > 0];
}

- (NSArray *)duplicateViewAllowFilePaths:(NSArray *)filePaths {
    //    infoTextField.stringValue = @"";
    NSMutableArray *retArray = [NSMutableArray array];
    NSArray *array = [QMDuplicateFileScanManager systemProtectPath];
    for (__strong NSString *path in filePaths) {
        
        //兼容 10.15 beta4, 用户的磁盘可能挂载到 "/" 也会挂载到 "/System/Volumes/Data"
        
        NSString *dataSystemPath = @"/System/Volumes/Data";
        if([path hasPrefix: dataSystemPath]){
            path = [path substringFromIndex:dataSystemPath.length];
        }
        
        BOOL isExist = [[NSFileManager defaultManager] fileExistsAtPath:path];
        if(!isExist){
            NSLog(@"%s path not exist :%@",__FUNCTION__, path);
            continue;
        }
        
        // 允许 iCloud 目录 (iCloud目录是~/Library/Mobile Documents/com~apple~CloudDocs) 内部的文件夹并不在这个目录下
        if([LMiCloudPathHelper isICloudPath:path]){
            path = [LMiCloudPathHelper getICloudContainerPath];
        }

        
        
        for (NSString *protectPath in array) {
            if ([path hasPrefix:protectPath] && ![LMiCloudPathHelper isICloudSubPath:path]) {
                NSLog(@"你选择了系统保护文档");
                return nil;
            }
        }
        
        // 是否是 app
        NSURL *contentURL = [NSURL fileURLWithPath:path];
        NSNumber *isPackage = nil;
        [contentURL getResourceValue:&isPackage forKey:NSURLIsPackageKey error:NULL];
        
        if(isPackage && [isPackage boolValue] && [[path lastPathComponent] hasSuffix:@".app"]){
            continue;
        }else{
            // 是否是文件夹
            BOOL isDir = NO;
            if ([[NSFileManager defaultManager] fileExistsAtPath:path isDirectory:&isDir] && isDir){
                [retArray addObject:path];
            }
        }

      
    }

    if ([retArray count] > 0) {
        //        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:kFirstDragDropFiles];
        //        [dropTipsImageView removeFromSuperview];
    }
    return retArray;
}


- (void)removeAllChoosePath {
    [_startScanBtn setEnabled:NO];
}

- (void)addFolderAction {

}


- (void)cancelAddAction {

}

@end



//@im
