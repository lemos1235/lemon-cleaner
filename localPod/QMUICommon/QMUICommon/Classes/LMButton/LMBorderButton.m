//
//  LMBorderButton.m
//  QMUICommon
//

#import "LMBorderButton.h"

@implementation LMBorderButton

- (NSColor *)backgroundColor {
    CGFloat alpha = !self.enabled ? 0.04 : self.highlighted ? 0.18 : self.hovered ? 0.12 : 0.07;
    return [NSColor.labelColor colorWithAlphaComponent:alpha];
}

- (NSColor *)titleColor {
    return self.enabled ? NSColor.labelColor : NSColor.tertiaryLabelColor;
}

@end
