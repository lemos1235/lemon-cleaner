//
//  LMDiskUsageRingView.m
//  LemonClener
//

#import "LMDiskUsageRingView.h"
#import <QMCoreFunction/NSColor+Extension.h>
#import <QMCoreFunction/NSBundle+LMLanguage.h>

static const CGFloat kLineWidth = 18;
static const double kNearlyFull = 0.9;      // 超过后改用红色提示空间紧张

@implementation LMDiskUsageRingView

- (void)setProgress:(double)progress {
    _progress = MAX(0, MIN(1, progress));
    self.needsDisplay = YES;
    self.accessibilityElement = YES;
    self.accessibilityRole = NSAccessibilityStaticTextRole;
    self.accessibilityValue = [NSString stringWithFormat:@"%@ %@", self.percentText, self.captionText];
}

- (NSString *)percentText {
    return [NSString stringWithFormat:@"%.0f%%", self.progress * 100];
}

- (NSString *)captionText {
    return LMLocalizedSelfBundleString(@"磁盘已用", nil);
}

- (NSBezierPath *)arcWithProgress:(double)progress {
    NSPoint center = NSMakePoint(NSMidX(self.bounds), NSMidY(self.bounds));
    CGFloat radius = (MIN(NSWidth(self.bounds), NSHeight(self.bounds)) - kLineWidth) / 2;
    NSBezierPath *path = [NSBezierPath bezierPath];
    [path appendBezierPathWithArcWithCenter:center radius:radius startAngle:90 endAngle:90 - 360 * progress clockwise:YES];
    path.lineWidth = kLineWidth;
    path.lineCapStyle = NSLineCapStyleRound;
    return path;
}

- (void)drawRect:(NSRect)dirtyRect {
    [[NSColor.labelColor colorWithAlphaComponent:0.07] setStroke];
    [[self arcWithProgress:1] stroke];
    if (self.progress <= 0) {
        return;
    }

    [NSGraphicsContext saveGraphicsState];
    CGContextRef context = NSGraphicsContext.currentContext.CGContext;
    CGPathRef arc = CGPathCreateMutable();
    CGPoint center = CGPointMake(NSMidX(self.bounds), NSMidY(self.bounds));
    CGFloat radius = (MIN(NSWidth(self.bounds), NSHeight(self.bounds)) - kLineWidth) / 2;
    CGPathAddArc((CGMutablePathRef)arc, NULL, center.x, center.y, radius, M_PI_2, M_PI_2 - 2 * M_PI * self.progress, true);
    CGPathRef outline = CGPathCreateCopyByStrokingPath(arc, NULL, kLineWidth, kCGLineCapRound, kCGLineJoinRound, 0);
    CGContextAddPath(context, outline);
    CGContextClip(context);
    BOOL nearlyFull = self.progress >= kNearlyFull;
    NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:[NSColor colorWithHex:nearlyFull ? 0xFF8A65 : 0xFFD84F]
                                                         endingColor:[NSColor colorWithHex:nearlyFull ? 0xF04438 : 0xFFA31A]];
    [gradient drawInRect:self.bounds angle:-60];
    CGPathRelease(outline);
    CGPathRelease(arc);
    [NSGraphicsContext restoreGraphicsState];

    NSFont *percentFont = [NSFont monospacedDigitSystemFontOfSize:48 weight:NSFontWeightSemibold];
    [self drawText:self.percentText font:percentFont color:NSColor.labelColor centerY:NSMidY(self.bounds) + 10];
    [self drawText:self.captionText font:[NSFont systemFontOfSize:13] color:NSColor.secondaryLabelColor centerY:NSMidY(self.bounds) - 28];
}

- (void)drawText:(NSString *)text font:(NSFont *)font color:(NSColor *)color centerY:(CGFloat)centerY {
    NSDictionary *attributes = @{NSFontAttributeName : font, NSForegroundColorAttributeName : color};
    NSSize size = [text sizeWithAttributes:attributes];
    [text drawAtPoint:NSMakePoint(NSMidX(self.bounds) - size.width / 2, centerY - size.height / 2) withAttributes:attributes];
}

@end
