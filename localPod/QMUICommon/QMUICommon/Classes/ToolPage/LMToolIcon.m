//
//  LMToolIcon.m
//  QMUICommon
//

#import "LMToolIcon.h"
#import <QMCoreFunction/NSColor+Extension.h>

@implementation LMToolIcon

+ (NSImage *)imageWithToolClassName:(NSString *)className size:(CGFloat)size {
    NSDictionary<NSString *, NSNumber *> *kinds = @{
        @"McBigFileWndController" : @(LMToolIconBigFile),
        @"LMDuplicateWindowController" : @(LMToolIconDuplicate),
        @"LMPhotoCleanerWndController" : @(LMToolIconPhoto),
        @"PrivacyWindowController" : @(LMToolIconPrivacy),
        @"McSpaceAnalyseWndController" : @(LMToolIconDisk),
    };
    NSNumber *kind = kinds[className];
    NSAssert(kind != nil, @"%@ 没有登记图标", className);
    return [self imageWithKind:kind.integerValue size:size];
}

+ (NSImage *)imageWithKind:(LMToolIconKind)kind size:(CGFloat)size {
    NSString *symbolName = nil;
    NSColor *color = nil;
    switch (kind) {
        case LMToolIconBigFile:
            symbolName = @"shippingbox.fill";
            color = [NSColor colorWithHex:0x3B82F6];
            break;
        case LMToolIconDuplicate:
            symbolName = @"doc.on.doc.fill";
            color = [NSColor colorWithHex:0x8B5CF6];
            break;
        case LMToolIconPhoto:
            symbolName = @"photo.fill.on.rectangle.fill";
            color = [NSColor colorWithHex:0xEC5A8D];
            break;
        case LMToolIconPrivacy:
            symbolName = @"hand.raised.fill";
            color = [NSColor colorWithHex:0x14B8A6];
            break;
        case LMToolIconDisk:
            symbolName = @"internaldrive.fill";
            color = [NSColor colorWithHex:0xF59E0B];
            break;
        case LMToolIconDone:
            symbolName = @"checkmark";
            color = [NSColor colorWithHex:0x10B27C];
            break;
        case LMToolIconPermission:
            symbolName = @"lock.fill";
            color = [NSColor colorWithHex:0x3B82F6];
            break;
        case LMToolIconWarning:
            symbolName = @"exclamationmark";
            color = [NSColor colorWithHex:0xF59E0B];
            break;
    }
    NSImageSymbolConfiguration *configuration = [[NSImageSymbolConfiguration configurationWithPointSize:size * 0.44 weight:NSFontWeightMedium]
                                                 configurationByApplyingConfiguration:[NSImageSymbolConfiguration configurationWithPaletteColors:@[NSColor.whiteColor]]];
    NSImage *symbol = [[NSImage imageWithSystemSymbolName:symbolName accessibilityDescription:nil] imageWithSymbolConfiguration:configuration];

    return [NSImage imageWithSize:NSMakeSize(size, size) flipped:NO drawingHandler:^BOOL(NSRect rect) {
        CGFloat radius = size * 0.25;
        NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:[color blendedColorWithFraction:0.25 ofColor:NSColor.whiteColor]
                                                             endingColor:color];
        [gradient drawInBezierPath:[NSBezierPath bezierPathWithRoundedRect:rect xRadius:radius yRadius:radius] angle:-90];
        NSSize symbolSize = symbol.size;
        [symbol drawInRect:NSMakeRect((size - symbolSize.width) / 2, (size - symbolSize.height) / 2, symbolSize.width, symbolSize.height)];
        return YES;
    }];
}

@end
