//
//  LMSpaceMainViewController.h
//  LemonSpaceAnalyse
//
//  
//

#import "LMSpaceBaseViewController.h"

@class LMItem;

@protocol LMSpaceMainViewControllerDelegate <NSObject>

-(void)spaceMainViewControllerEnd:(LMItem *)topItem;

@end

@interface LMSpaceMainViewController : LMSpaceBaseViewController

@property (nonatomic, weak) id<LMSpaceMainViewControllerDelegate> delegete;

- (void)showStartView;
/// 是否正在扫描
@property (nonatomic, readonly) BOOL scanning;
- (void)restartScan;
- (void)SpaceMainWindowShouldClose;
@end


