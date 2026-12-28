//
//  LMDiskUsageRingView.h
//  LemonClener
//

#import <Cocoa/Cocoa.h>

/// 首页的磁盘用量环，中间显示已用百分比
@interface LMDiskUsageRingView : NSView

/// 0 ~ 1
@property (nonatomic, assign) double progress;

@end
