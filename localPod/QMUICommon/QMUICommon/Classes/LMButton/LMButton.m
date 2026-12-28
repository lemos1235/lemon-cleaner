//
//  LMButton.m
//  QMUICommon
//

#import "LMButton.h"
#import <QMCoreFunction/NSColor+Extension.h>

@implementation LMButton {
    NSTrackingArea *_hoverArea;
}

- (void)updateTrackingAreas {
    [super updateTrackingAreas];
    if (_hoverArea == nil) {
        // 无边框弹窗不一定能成为 key window，不能用 ActiveInKeyWindow
        _hoverArea = [[NSTrackingArea alloc] initWithRect:NSZeroRect
                                                  options:NSTrackingMouseEnteredAndExited | NSTrackingActiveInActiveApp | NSTrackingInVisibleRect
                                                    owner:self
                                                 userInfo:nil];
        [self addTrackingArea:_hoverArea];
    }
}

- (void)mouseEntered:(NSEvent *)event {
    _hovered = YES;
    self.needsDisplay = YES;
}

- (void)mouseExited:(NSEvent *)event {
    _hovered = NO;
    self.needsDisplay = YES;
}

- (void)viewDidHide {
    [super viewDidHide];
    _hovered = NO;      // 隐藏时收不到 mouseExited
}

- (NSColor *)backgroundColor {
    if (!self.enabled) {
        return [NSColor.labelColor colorWithAlphaComponent:0.08];
    }
    return [NSColor colorWithHex:self.highlighted ? 0x0A8F62 : self.hovered ? 0x0DA270 : 0x10B27C];
}

- (NSColor *)titleColor {
    return self.enabled ? NSColor.whiteColor : NSColor.tertiaryLabelColor;
}

- (NSBezierPath *)shape {
    CGFloat height = NSHeight(self.bounds);
    CGFloat radius = height >= 36 ? height / 2 : 6;
    return [NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:radius yRadius:radius];
}

- (NSFont *)titleFont {
    CGFloat height = NSHeight(self.bounds);
    return height >= 36 ? [NSFont systemFontOfSize:16 weight:NSFontWeightSemibold]
                        : [NSFont systemFontOfSize:height >= 28 ? 13 : 12 weight:NSFontWeightMedium];
}

- (NSSize)intrinsicContentSize {
    CGFloat width = [self.title sizeWithAttributes:@{NSFontAttributeName : [self titleFont]}].width;
    return NSMakeSize(ceil(width) + 28, NSViewNoIntrinsicMetric);
}

- (void)setTitle:(NSString *)title {
    [super setTitle:title];
    [self invalidateIntrinsicContentSize];
}

- (void)drawRect:(NSRect)dirtyRect {
    [self.backgroundColor setFill];
    [[self shape] fill];

    NSDictionary *attributes = @{NSFontAttributeName : [self titleFont], NSForegroundColorAttributeName : self.titleColor};
    NSSize size = [self.title sizeWithAttributes:attributes];
    [self.title drawAtPoint:NSMakePoint(NSMidX(self.bounds) - size.width / 2, NSMidY(self.bounds) - size.height / 2)
             withAttributes:attributes];
}

- (NSRect)focusRingMaskBounds {
    return self.bounds;
}

- (void)drawFocusRingMask {
    [[self shape] fill];
}

@end
