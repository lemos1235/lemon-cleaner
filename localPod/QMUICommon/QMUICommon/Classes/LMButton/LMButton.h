//
//  LMButton.h
//  QMUICommon
//

#import <Cocoa/Cocoa.h>

/// 主操作按钮：绿色底、白色文字。高度不小于 36 时为胶囊形大按钮，否则为圆角小按钮
@interface LMButton : NSButton

- (NSColor *)backgroundColor;
- (NSColor *)titleColor;
@property (nonatomic, readonly) BOOL hovered;

@end
