//
//  LMToolCardView.h
//  Lemon
//

#import <Cocoa/Cocoa.h>
#import <LemonClener/ToolModel.h>

/// 主界面右侧的小工具卡片：图标、名称、说明，可选磁盘用量条
@interface LMToolCardView : NSButton

@property (nonatomic, readonly) ToolModel *toolModel;

/// wide 为 YES 时图标与文字横向排列，底部显示用量条
- (instancetype)initWithToolModel:(ToolModel *)toolModel wide:(BOOL)wide;

- (void)setUsedBytes:(long long)usedBytes totalBytes:(long long)totalBytes;

@end
