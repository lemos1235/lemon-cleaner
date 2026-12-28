//
//  LMToolPageView.h
//  QMUICommon
//

#import <Cocoa/Cocoa.h>
#import "LMToolIcon.h"
#import "LMButton.h"
#import "LMBorderButton.h"
#import "QMProgressView.h"

/// 工具窗口的开始、扫描、无结果、完成页：图标、标题、说明自上而下居中排列，其余内容按添加顺序接在后面
@interface LMToolPageView : NSView

@property (nonatomic, readonly) NSTextField *titleLabel;
/// 单行，过长时省略中间部分，扫描时可直接用来显示路径
@property (nonatomic, readonly) NSTextField *descLabel;

- (instancetype)initWithIcon:(LMToolIconKind)icon title:(NSString *)title desc:(NSString *)desc;

- (QMProgressView *)addProgressView;
- (LMButton *)addPrimaryButtonWithTitle:(NSString *)title target:(id)target action:(SEL)action;
- (LMBorderButton *)addSecondaryButtonWithTitle:(NSString *)title target:(id)target action:(SEL)action;
/// 把 view 放进圆角卡片
- (void)addCardWithView:(NSView *)view size:(NSSize)size;

/// 添加到 view 并铺满
- (void)showInView:(NSView *)view;

@end
