//
//  LMFolderDropOverlayView.m
//  QMUICommon
//

#import "LMFolderDropOverlayView.h"
#import <Masonry/Masonry.h>
#import <QMCoreFunction/NSColor+Extension.h>
#import "LMAppThemeHelper.h"

@implementation LMFolderDropOverlayView

- (instancetype)initWithText:(NSString *)text {
    self = [super initWithFrame:NSZeroRect];
    if (self) {
        self.hidden = YES;
        NSImageSymbolConfiguration *configuration = [NSImageSymbolConfiguration configurationWithPointSize:40 weight:NSFontWeightMedium];
        NSImageView *iconView = [NSImageView imageViewWithImage:[[NSImage imageWithSystemSymbolName:@"folder.fill.badge.plus" accessibilityDescription:nil] imageWithSymbolConfiguration:configuration]];
        iconView.contentTintColor = self.accentColor;
        NSTextField *label = [NSTextField labelWithString:text];
        label.font = [NSFont systemFontOfSize:15 weight:NSFontWeightMedium];
        NSStackView *stack = [NSStackView stackViewWithViews:@[iconView, label]];
        stack.orientation = NSUserInterfaceLayoutOrientationVertical;
        stack.spacing = 14;
        [self addSubview:stack];
        [stack mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self);
        }];
        // 图标自带拖放处理，会截走拖拽事件
        [iconView unregisterDraggedTypes];
    }
    return self;
}

- (NSColor *)accentColor {
    return [NSColor colorWithHex:0x3B82F6];
}

- (void)drawRect:(NSRect)dirtyRect {
    NSBezierPath *path = [NSBezierPath bezierPathWithRoundedRect:NSInsetRect(self.bounds, 1, 1) xRadius:16 yRadius:16];
    [[LMAppThemeHelper getMainBgColor] setFill];
    [path fill];
    [[self.accentColor colorWithAlphaComponent:0.08] setFill];
    [path fill];
    CGFloat dash[] = {8, 6};
    [path setLineDash:dash count:2 phase:0];
    path.lineWidth = 2;
    [self.accentColor setStroke];
    [path stroke];
}

- (void)showInView:(NSView *)view {
    [view addSubview:self];
    [self mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(view).insets(NSEdgeInsetsMake(36, 28, 28, 28));
    }];
}

@end
