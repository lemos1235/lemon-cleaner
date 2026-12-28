//
//  LMToolCardView.h
//  Lemon
//

#import <Cocoa/Cocoa.h>
#import <LemonClener/ToolModel.h>

/// 首页右侧的工具行：彩色图标、名称、说明
@interface LMToolCardView : NSButton

@property (nonatomic, readonly) ToolModel *toolModel;

/// symbolName 为 SF Symbols 名称
- (instancetype)initWithToolModel:(ToolModel *)toolModel symbolName:(NSString *)symbolName color:(NSColor *)color;

@end
