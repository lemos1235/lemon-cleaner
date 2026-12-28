//
//  LMScanViewController.m
//  LemonPhotoCleaner
//
//  
//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMScanViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <QMUICommon/QMProgressView.h>
#import "ImageGroupCompare.h"
#import "LMPhotoCleanerWndController.h"
#import "LMSimilarPhotoGroup.h"
#import <QMCoreFunction/NSColor+Extension.h>
#import <Masonry/Masonry.h>
#import <QMCoreFunction/LanguageHelper.h>
#import <QMCoreFunction/NSButton+Extension.h>
#import <QMCoreFunction/NSTimer+Extension.h>
#import <QMUICommon/LMAppThemeHelper.h>

static NSTimeInterval kCollectionPathsProgressTimeInterval = 0.3;
// 外接硬盘的起始路径
static NSString * const kExternalStoragePathPrefix = @"/volumes";

BOOL FileCheckCanRemove(NSString *path) {
    NSFileManager *fm = [NSFileManager defaultManager];
    BOOL isDir = NO;
    if (![fm fileExistsAtPath:path isDirectory:&isDir])
        return NO;
    // 过滤只读目录
    if (isDir && ![fm isWritableFileAtPath:path])
        return NO;
    return [fm isDeletableFileAtPath:path];
}

@interface LMScanViewController ()


@property (nonatomic, strong) NSTextField *currentPath;
@property (nonatomic, strong) QMProgressView *progressIndicator;
@property (nonnull,nonatomic) NSMutableArray<NSMutableArray<NSString *> *> *resultData;
@property (nonatomic) ImageGroupCompare *imageGroupCompare;

@property (nonatomic) NSTimer *collectionPathsProgressTimer;
@property (nonatomic) NSInteger timerCount;

@end

@implementation LMScanViewController



- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
}

-(void)setupViews{
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconPhoto
                                                          title:NSLocalizedStringFromTableInBundle(@"LMScanViewController_initViewText_scanningTitleTextField_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:NSLocalizedStringFromTableInBundle(@"LMScanViewController_initViewText_currentPath_2", nil, [NSBundle bundleForClass:[self class]], @"")];
    self.currentPath = page.descLabel;
    self.progressIndicator = [page addProgressView];
    [page addSecondaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMScanViewController_initViewText_cancelBtn_1", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(actionCancel:)];
    [page showInView:self.view];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    self.timerCount = 0;
    __weak typeof(self) weakSelf = self;
    self.collectionPathsProgressTimer = [NSTimer timerWithTimeInterval:kCollectionPathsProgressTimeInterval repeats:YES handler:^{
        [weakSelf timerAction];
    }];
    
    [[NSRunLoop currentRunLoop]addTimer:self.collectionPathsProgressTimer forMode:NSRunLoopCommonModes];
    [self.collectionPathsProgressTimer fire];
    
    // Do view setup here.
    //NSLog(@"viewDidLoad scanPaths %@", self.scanPaths);
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(onScanResult:) name:ReloadSimilatorImageTableView object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(updateProgress:) name:SimilatorImageScanProgress object:nil];
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(updateScanPath:) name:SimilatorImageScanPath object:nil];
    
    [[NSNotificationCenter defaultCenter]addObserver:self selector:@selector(cancelAction) name:SimilatorImageScanCancel object:nil];

    NSLog(@"did load %@", [NSThread currentThread]);
}

- (void)timerAction {
    self.timerCount++;
    NSString *descriptionString = NSLocalizedStringFromTableInBundle(@"LMScanViewController_timerAction_descriptionString _1", nil, [NSBundle bundleForClass:[self class]], @"");
    NSInteger leftTimerCount =   3 - self.timerCount%3;
    for (NSInteger index = 0; index <= self.timerCount%3; index++) {
        descriptionString = [descriptionString stringByAppendingString:@"."];
    }
    
    for (NSInteger index = 0; index <= leftTimerCount; index++) {
        descriptionString = [descriptionString stringByAppendingString:@" "];
    }
    
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.currentPath setStringValue:descriptionString];
    });
}


- (void)cancelAction {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.imageGroupCompare cancelScan];
}

- (void)updateProgress:(NSNotification*)notificer{
    dispatch_async(dispatch_get_main_queue(), ^{
        NSString *resultStr = [notificer.object mutableCopy];
        if (self.progressIndicator.actionEnd || [resultStr floatValue] >= 1) {
            self.progressIndicator.value = [resultStr floatValue] > 1?1:[resultStr floatValue];
        }
        
    });
}

- (void)updateScanPath:(NSNotification*)notificer{
   
//    [self.currentPath setLineBreakMode:NSLineBreakByTruncatingHead];

    dispatch_async(dispatch_get_main_queue(), ^{
        if(self.collectionPathsProgressTimer != nil){
            [self.collectionPathsProgressTimer invalidate];
            self.collectionPathsProgressTimer = nil;
        }
        NSString *resultStr = [notificer.object mutableCopy];

        if(nil == resultStr)
            return ;
        
        [self.currentPath setStringValue:resultStr] ;
        [self.currentPath setNeedsDisplay:true];        
    });
}

- (void)scan:(NSArray<NSString *> *)scanPaths {
    self.resultData = [NSMutableArray array];
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        [self.resultData removeAllObjects];
        self.imageGroupCompare = [ImageGroupCompare new];
//        [self.imageGroupCompare stepCalater:scanPaths];
        [self.imageGroupCompare photoCompareWithPathArray:scanPaths];
    });
}

-(void) onScanResult:(NSNotification*)notificer {
    NSLog(@"LMPhotoCleaner--onScanResult:notificer");
    NSMutableArray *result = [notificer.object mutableCopy];
    [self showResultView:result withCancelAction:NO];
}

- (void)showResultView:(NSMutableArray*)result withCancelAction:(BOOL) isClickCancelAction{
    NSMutableArray<LMSimilarPhotoGroup *> *groupResult = [[NSMutableArray alloc] init];
    BOOL isDirectory;
    NSFileManager *fileManager = [NSFileManager defaultManager];
 
    for (NSMutableDictionary *dic in result) {
        LMSimilarPhotoGroup *group = [[LMSimilarPhotoGroup alloc] init];
        group.groupName = dic[SECTION_HEADER];
        
        NSString *preferPath = dic[PREFER_PATH];
        NSMutableArray *sumTempArray = [NSMutableArray new];
        if([dic.allKeys containsObject:SOURCE_PATH] ){
            NSString *sourcePath = [dic objectForKey:SOURCE_PATH];
            if (sourcePath != nil &&sourcePath.length > 0) {
                [sumTempArray addObject:dic[SOURCE_PATH]];
            }
        }
        NSArray *sectionArray = dic[CHILDREN];
        for (NSDictionary *dicTemp in sectionArray) {
            NSString *targetPath = [dicTemp objectForKey:TARGET_PATH];
            if(nil != targetPath){
                [sumTempArray addObject:[dicTemp objectForKey:TARGET_PATH]];
            }
        }
        
        for (NSString *path in sumTempArray) {
            LMPhotoItem *item = [[LMPhotoItem alloc] init];
            item.path = path;
            BOOL isExist = [fileManager fileExistsAtPath:item.path isDirectory:&isDirectory];
            if(!isExist) continue;
            item.imageSize = [self fileSizeAtPath:path];
            
            if (!FileCheckCanRemove(item.path)) {
                // 只读
                item.isPrefer = NO;
                item.isSelected = NO;
                item.canRemove = NO;
                item.externalStorage = [[item.path lowercaseString] hasPrefix:kExternalStoragePathPrefix];
            } else {
                if ([path isEqualToString:preferPath]) {
                    item.isPrefer = YES;
                    item.isSelected = NO;
                } else {
                    item.isPrefer = NO;
                    item.isSelected = YES;
                }
                item.canRemove = YES;
            }
            [group.items addObject:item];
        }
        if(group.items.count > 0){
            [groupResult addObject:group];
        }
    }
    NSLog(@"LMPhotoCleaner--->showResultView_groupResult.count:%lu",(unsigned long)[groupResult count]);
//    for(LMSimilarPhotoGroup *group in groupResult){
//        NSLog(@"LMPhotoCleaner--->groupResult_groupName:%@, groupCount:%d",group.groupName,group.items.count);
//    }
    if ([groupResult count] == 0) {
        NSLog(@"LMPhotoCleaner--->showResultView_groupResult_count_0");
        if (isClickCancelAction) {
            [self.view.window.windowController showNoSimilarPhotoViewController:NSLocalizedStringFromTableInBundle(@"LMScanViewController_showResultView_1553065843_1", nil, [NSBundle bundleForClass:[self class]], @"")];
        } else {
            [self.view.window.windowController showNoSimilarPhotoViewController:NSLocalizedStringFromTableInBundle(@"LMScanViewController_showResultView_1553065843_2", nil, [NSBundle bundleForClass:[self class]], @"")];
        }
    } else {
        NSMutableArray <LMSimilarPhotoGroup *>*resultDateForShowVC = (NSMutableArray <LMSimilarPhotoGroup *>*)[groupResult sortedArrayWithOptions:NSSortStable usingComparator:
                                                                                                  ^NSComparisonResult(id  _Nonnull obj1, id  _Nonnull obj2) {
           LMSimilarPhotoGroup *value1 =  (LMSimilarPhotoGroup*)obj1;
           LMSimilarPhotoGroup *value2 =  (LMSimilarPhotoGroup*)obj2;
           NSString *groupName1 = nil;
           NSString *groupName2 = nil;
           if ([LanguageHelper getCurrentSystemLanguageType] ==SystemLanguageTypeChinese) {
               groupName1 = [value1.groupName stringByReplacingOccurrencesOfString:@"年" withString:@""];
               groupName1 = [groupName1 stringByReplacingOccurrencesOfString:@"月" withString:@""];
               groupName1 = [groupName1 stringByReplacingOccurrencesOfString:@"日" withString:@""];
                                                                                                          
               groupName2 = [value2.groupName stringByReplacingOccurrencesOfString:@"年" withString:@""];
               groupName2 = [groupName2 stringByReplacingOccurrencesOfString:@"月" withString:@""];
               groupName2 = [groupName2 stringByReplacingOccurrencesOfString:@"日" withString:@""];
           }else{
               groupName1 = [value1.groupName stringByReplacingOccurrencesOfString:@"-" withString:@""];
               groupName2 = [value2.groupName stringByReplacingOccurrencesOfString:@"-" withString:@""];
           }
                                                                                                      
           if ([groupName1 intValue] < [groupName2 intValue]) {
               return NSOrderedDescending;
           }else if ([groupName1 intValue] == [groupName2 intValue]){
              return NSOrderedSame;
           }else{
              return NSOrderedAscending;
           }
           }];
        for(LMSimilarPhotoGroup *group in resultDateForShowVC){
            NSLog(@"LMPhotoCleaner--->resultDateForShowVC_groupName:%@",group.groupName);
        }
       
        [self.view.window.windowController showResultView: resultDateForShowVC];
        [self.imageGroupCompare cancelScan];
        self.imageGroupCompare = nil;
    }
}

- (double)fileSizeAtPath:(NSString*)filePath
{
    NSFileManager* manager = [NSFileManager defaultManager];
    if ([manager fileExistsAtPath:filePath]){
        return [[manager attributesOfItemAtPath:filePath error:nil] fileSize];
    }
    return 0;
}

- (void)actionCancel:(id)sender {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self showResultView:[self.imageGroupCompare.resultData mutableCopy] withCancelAction:YES];
    [self.imageGroupCompare cancelScan];
    self.imageGroupCompare = nil;
}

-(void)dealloc{
    NSLog(@"Super Dealloc _______________________ ，%@",[self className]);
}

@end
