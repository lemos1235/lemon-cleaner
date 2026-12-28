//
//  LMButton.m
//  QMUICommon
//

#import "LMButton.h"
#import <QMCoreFunction/NSColor+Extension.h>

@interface LMButton ()
@property (nonatomic, assign) BOOL hovered;
@end

@implementation LMButton

- (void)updateTrackingAreas {
    [super updateTrackingAreas];
    if (self.trackingAreas.count == 0) {
        [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect
                                                           options:NSTrackingMouseEnteredAndExited | NSTrackingActiveInKeyWindow | NSTrackingInVisibleRect
                                                             owner:self
                                                          userInfo:nil]];
    }
}

- (void)mouseEntered:(NSEvent *)event {
    self.hovered = YES;
}

- (void)mouseExited:(NSEvent *)event {
    self.hovered = NO;
}

- (void)setHovered:(BOOL)hovered {
    _hovered = hovered;
    self.needsDisplay = YES;
}

- (NSBezierPath *)shape {
    CGFloat radius = NSHeight(self.bounds) / 2;
    return [NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:radius yRadius:radius];
}

- (void)drawRect:(NSRect)dirtyRect {
    NSColor *color = [NSColor colorWithHex:self.highlighted ? 0x0A8F62 : self.hovered ? 0x0DA270 : 0x10B27C];
    [[color colorWithAlphaComponent:self.enabled ? 1 : 0.4] setFill];
    [[self shape] fill];

    NSDictionary *attributes = @{NSFontAttributeName : [NSFont systemFontOfSize:16 weight:NSFontWeightSemibold],
                                 NSForegroundColorAttributeName : NSColor.whiteColor};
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
