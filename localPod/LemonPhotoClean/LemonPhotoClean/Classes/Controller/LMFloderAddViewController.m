//
//  LMFloderAddViewController.m
//  LemonPhotoCleaner
//
//  
//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMFloderAddViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <QMUICommon/LMFolderDropOverlayView.h>
#import "LMPhotoFileScanManager.h"
#import "LMPhotoCleanerWndController.h"
#import <QMUICommon/LMViewHelper.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/LMiCloudPathHelper.h>
#import <QMCoreFunction/NSString+Extension.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/NSFontHelper.h>
#import <Photos/Photos.h>
#import <QMCoreFunction/QMShellExcuteHelper.h>
#import <QMCoreFunction/NSString+Extension.h>
#import <QMCoreFunction/LanguageHelper.h>
#import <QMCoreFunction/LMAuthorizationManager.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import <QMUICommon/LMPermissionGuideWndController.h>
#import <FMDB/FMDB.h>
#import <QMCoreFunction/McCoreFunction.h>
#import "FileMangerHelper.h"
#import <QMUICommon/PathSelectViewController.h>
#import <QMCoreFunction/NSBezierPath+Extension.h>
#import <QMUICommon/QMUICommon-umbrella.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMUICommon/FullDiskAccessPermissionViewController.h>

@interface LMFloderAddViewController ()<LMFolderSelectorDelegate, NSDraggingDestination>{
    NSTimeInterval addActionClickTimeInterval;
    PathSelectViewController *pathSelectViewController;
}

@property (nonatomic,nonnull) NSButton *operateButton;
@property (nonatomic, strong) LMFolderDropOverlayView *dragShadowView;


@end


@implementation LMFloderAddViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    pathSelectViewController = [[PathSelectViewController alloc]init];
    pathSelectViewController.sourceType = 1;    //相似照片
    pathSelectViewController.delegate = self;
    [self addChildViewController:pathSelectViewController];

    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconPhoto
                                                          title:NSLocalizedStringFromTableInBundle(@"LMFloderAddViewController_initViewText_titleTextFileld_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:NSLocalizedStringFromTableInBundle(@"LMFloderAddViewController_initViewText_descTextField_2", nil, [NSBundle bundleForClass:[self class]], @"")];
    [page addCardWithView:pathSelectViewController.view size:NSMakeSize(400, 80)];
    self.operateButton = [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMFloderAddViewController_viewDidLoad_1553065843_1", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(actionStartScan)];
    [self.operateButton setEnabled:NO];
    [page showInView:self.view];

    [self initShadowView];
}

/// 创建拖拽的蒙层 响应拖拽效果，拖拽时响应蒙层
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

- (void)duplicateChoosePathChanged:(NSString *)path isRemove:(BOOL)remove
{
    NSString *photoPath = [NSString stringWithFormat:@"%@/Pictures", [NSString getUserHomePath]];
    NSString *photoslibraryPath = @"photoslibrary";

    [self.operateButton setEnabled:[[pathSelectViewController getChoosePaths] count] > 0];
}

- (NSArray *)duplicateViewAllowFilePaths:(NSArray *)filePaths
{
    //    infoTextField.stringValue = @"";
    NSMutableArray * retArray = [NSMutableArray array];
    NSArray * array = [LMPhotoFileScanManager systemProtectPath];
    for (__strong NSString *path in filePaths)
    {
        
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
        
        if([LMiCloudPathHelper isICloudPath:path]){
            path = [LMiCloudPathHelper getICloudContainerPath];
        }
   
        for (NSString * protectPath in array)
        {
            if ([path hasPrefix:protectPath] && ![LMiCloudPathHelper isICloudSubPath:path])
            {
                NSLog(@"你选择了系统保护文档");
                return nil;
            }
        }
        
        if ([path containsString:@"Pictures/Photos Library"]) {
            [retArray addObject:path];
            continue;
        }
       
        BOOL isDir = NO;
        if ([[NSFileManager defaultManager] fileExistsAtPath:path isDirectory:&isDir] && isDir&&![path containsString:@".app"]){
            [retArray addObject:path];
        }
    }
    
    if ([retArray count] > 0)
    {
        //        [[NSUserDefaults standardUserDefaults] setBool:NO forKey:kFirstDragDropFiles];
        //        [dropTipsImageView removeFromSuperview];
    }
    return retArray;
}


- (void)removeAllChoosePath
{
    [self.operateButton setEnabled:NO];
}

- (void)addFloderAction{
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        self->addActionClickTimeInterval = [[NSDate date] timeIntervalSince1970];
    });
}

- (void)cancelAddAction{
    
}

- (void)addFolderAction {
    
}

//
//- (void)addFolderAction {
//
//}



- (void)addSystemPhotoLibraryPathAction{
    double startTime = [[NSDate date] timeIntervalSince1970];
    NSString *photoPath = [NSString stringWithFormat:@"%@/Pictures/Photos Library.photoslibrary", [NSString getUserHomePath]];
    
    BOOL isDirectory;
    NSFileManager *fileManager = [NSFileManager defaultManager];
    BOOL isExist = [fileManager fileExistsAtPath:photoPath isDirectory:&isDirectory];
    if(!isExist){
        photoPath = [NSString stringWithFormat:@"%@/Pictures/照片图库.photoslibrary", [NSString getUserHomePath]];
        isExist = [fileManager fileExistsAtPath:photoPath isDirectory:&isDirectory];
    }
    double endTime = [[NSDate date] timeIntervalSince1970];
    double getPathTime = endTime - startTime;
    NSLog(@"AddSystemPath---getTime:%f",getPathTime);
    NSLog(@"AddSystemPath---startAddTime:%f",endTime);
    
    [pathSelectViewController addFilePathToView:photoPath];
    
}

#pragma mark action
- (void)actionStartScan{
    NSLog(@"LMPhotoCleaner--->actionStartScan");
    //    NSArray *choosePaths = [selectorDropView duplicateChoosePaths];
    NSArray *choosePaths = [pathSelectViewController getChoosePaths];
    if (choosePaths == nil ||choosePaths.count == 0) {
        return;
    }
    
    //如果没有涉及系统相册不需要访问相册权限
    if([FileMangerHelper isContainPhotoLibraryWithPathArray:choosePaths] && [LMAuthorizationManager checkAuthorizationForAccessAlbum] == PhotoDenied){
        [self popAlertDialogForNeedPermission];
        return;
    };
    
    NSString *reportPathString = @"";
    for (NSString *path in choosePaths) {
        reportPathString = [reportPathString stringByAppendingString:path];
        reportPathString = [reportPathString stringByAppendingString:@","];
    }
    NSLog(@"LMPhotoCleaner--->actionStartScan--getSelectedPath:%@",reportPathString);
    
    LMPhotoCleanerWndController *mainWndController = (LMPhotoCleanerWndController*)self.view.window.windowController;
    [mainWndController showScanView:choosePaths];
}

/**
 判断照片图库是否存在，如果不存在不需要检查访问相册的权限
 
 @return YES：存在
 */
-(Boolean)checkPhotoLibraryExist{
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSString *photoHomePath = [NSString stringWithFormat:@"%@/Pictures/",[NSString getUserHomePath]];
    NSString *phtotPath = [photoHomePath stringByAppendingString:@"照片图库.photoslibrary"];
    Boolean isPhotoLibraryExist = YES;
    if(![fileManager fileExistsAtPath:phtotPath]){
        isPhotoLibraryExist = NO;
    }
    if(!isPhotoLibraryExist){
        phtotPath = [photoHomePath stringByAppendingString:@"Photos Library.photoslibrary"];
        if([fileManager fileExistsAtPath:phtotPath]){
            isPhotoLibraryExist = YES;
        }else{
            isPhotoLibraryExist = NO;
            NSLog(@"照片图库.photoslibrary is not exist");
        }
    }
    return isPhotoLibraryExist;
}

//- (void)viewWillLayout{
//    NSLog(@"LMFolderAddViewController---viewWillLayout");
//}


//-(Boolean)isContainPhotoLibraryWithPathArray:(NSArray*)rootPath{
//    for (NSString *path in rootPath) {
//        if ([path containsString:@".photoslibrary"]) {
//            return YES;
//        }
//    }
//    return NO;
//}


/**
 提示用户需要权限
 */
-(void)popAlertDialogForNeedPermission{
    NSString *title = NSLocalizedStringFromTableInBundle(@"LMFloderAddViewController_alertDialog_content_needPermission", nil, [NSBundle bundleForClass:[self class]], @"");
    NSAlert *alert = [NSAlert new];
    [alert addButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMFloderAddViewController_alertDialog_okButton_getPermission", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert addButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMFloderAddViewController_alertDialog_cancelButton", nil, [NSBundle bundleForClass:[self class]], @"")];
    [alert setMessageText:title];
    [alert beginSheetModalForWindow:[self.view window] completionHandler:^(NSModalResponse returnCode) {
        if(returnCode == NSAlertFirstButtonReturn){
            [alert.window orderOut:nil];    // 引导是模态窗口，先收起这个提示框
            [self openPermissinGuideWindow];
        }
    }];
}

-(void)openPermissinGuideWindow{
    LMPermissionGuideWndController *guide = [[LMPermissionGuideWndController alloc] initWithTitle:[self guideText:@"title"]
                                                                                             desc:[self guideText:@"descText"]
                                                                                            steps:@[[self guideText:@"step1"], [self guideText:@"step2"], [self guideText:@"step3"]]];
    guide.settingAction = ^{
        [LMAuthorizationManager openPrivacyPhotoPreference];
    };
    [guide runModalCenteredOnWindow:self.view.window];
}

- (NSString *)guideText:(NSString *)name {
    NSString *key = [@"LMFloderAddViewController_accessPhoto_permissionGuide_" stringByAppendingString:name];
    return NSLocalizedStringFromTableInBundle(key, nil, [NSBundle bundleForClass:[self class]], nil);
}

-(void)dealloc{
    NSLog(@"Super Dealloc _______________________ ，%@",[self className]);
}

@end
