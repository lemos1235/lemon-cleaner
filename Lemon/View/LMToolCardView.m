//
//  LMToolCardView.m
//  Lemon
//

#import "LMToolCardView.h"
#import <Masonry/Masonry.h>

static const CGFloat kCornerRadius = 12;
static const CGFloat kIconSize = 48;

#pragma mark - 图标底

@interface LMToolIconView : NSView
@property (nonatomic, strong) NSColor *color;
@end

@implementation LMToolIconView

- (void)drawRect:(NSRect)dirtyRect {
    NSGradient *gradient = [[NSGradient alloc] initWithStartingColor:[self.color blendedColorWithFraction:0.25 ofColor:NSColor.whiteColor]
                                                         endingColor:self.color];
    [gradient drawInBezierPath:[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:kCornerRadius yRadius:kCornerRadius] angle:-90];
}

@end

#pragma mark - 工具行

@interface LMToolCardView ()
@property (nonatomic, strong) NSImageView *chevronView;
@property (nonatomic, assign) BOOL hovered;
@end

@implementation LMToolCardView

- (instancetype)initWithToolModel:(ToolModel *)toolModel symbolName:(NSString *)symbolName color:(NSColor *)color {
    self = [super initWithFrame:NSZeroRect];
    if (self) {
        _toolModel = toolModel;
        self.bordered = NO;
        self.title = @"";
        [self setButtonType:NSButtonTypeMomentaryChange];
        self.wantsLayer = YES;
        self.layer.masksToBounds = NO;
        self.accessibilityLabel = toolModel.toolName;
        self.accessibilityHelp = toolModel.toolDesc;
        [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect
                                                           options:NSTrackingMouseEnteredAndExited | NSTrackingActiveInKeyWindow | NSTrackingInVisibleRect
                                                             owner:self
                                                          userInfo:nil]];
        [self setupViewsWithSymbolName:symbolName color:color];
    }
    return self;
}

- (NSTextField *)addLabel:(NSString *)text font:(NSFont *)font color:(NSColor *)color {
    NSTextField *label = [NSTextField labelWithString:text];
    label.font = font;
    label.textColor = color;
    label.lineBreakMode = NSLineBreakByTruncatingTail;
    [self addSubview:label];
    return label;
}

- (NSImageView *)symbolViewWithName:(NSString *)name size:(CGFloat)size weight:(NSFontWeight)weight color:(NSColor *)color {
    NSImage *image = [NSImage imageWithSystemSymbolName:name accessibilityDescription:nil];
    NSImageView *view = [NSImageView imageViewWithImage:[image imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPointSize:size weight:weight]]];
    view.contentTintColor = color;
    return view;
}

- (void)setupViewsWithSymbolName:(NSString *)symbolName color:(NSColor *)color {
    LMToolIconView *iconView = [[LMToolIconView alloc] init];
    iconView.color = color;
    [self addSubview:iconView];
    NSImageView *symbolView = [self symbolViewWithName:symbolName size:21 weight:NSFontWeightMedium color:NSColor.whiteColor];
    [iconView addSubview:symbolView];
    NSTextField *titleLabel = [self addLabel:self.toolModel.toolName font:[NSFont systemFontOfSize:15 weight:NSFontWeightSemibold] color:NSColor.labelColor];
    NSTextField *descLabel = [self addLabel:self.toolModel.toolDesc font:[NSFont systemFontOfSize:12.5] color:NSColor.secondaryLabelColor];
    self.chevronView = [self symbolViewWithName:@"chevron.right" size:13 weight:NSFontWeightSemibold color:NSColor.tertiaryLabelColor];
    [self addSubview:self.chevronView];

    [iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.equalTo(@(kIconSize));
        make.left.equalTo(self).offset(20);
        make.centerY.equalTo(self);
    }];
    [symbolView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(iconView);
    }];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconView.mas_right).offset(16);
        make.right.lessThanOrEqualTo(self.chevronView.mas_left).offset(-16);
        make.bottom.equalTo(self.mas_centerY).offset(-1);
    }];
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(titleLabel);
        make.right.lessThanOrEqualTo(self.chevronView.mas_left).offset(-16);
        make.top.equalTo(self.mas_centerY).offset(3);
    }];
    [self.chevronView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self).offset(-20);
        make.centerY.equalTo(self);
    }];
}

#pragma mark - 外观

- (BOOL)wantsUpdateLayer {
    return YES;
}

- (void)updateLayer {
    CALayer *layer = self.layer;
    layer.cornerRadius = kCornerRadius;
    layer.backgroundColor = [NSColor colorNamed:self.highlighted ? @"tool_card_pressed_color" : @"tool_card_bg_color"].CGColor;
    layer.shadowColor = NSColor.blackColor.CGColor;
    layer.shadowOffset = CGSizeMake(0, self.hovered ? -3 : -1);
    layer.shadowRadius = self.hovered ? 8 : 2;
    layer.shadowOpacity = self.hovered ? 0.12 : 0.06;
    self.chevronView.contentTintColor = self.hovered ? NSColor.labelColor : NSColor.tertiaryLabelColor;
}

- (void)setHighlighted:(BOOL)highlighted {
    [super setHighlighted:highlighted];
    self.needsDisplay = YES;
}

- (void)setHovered:(BOOL)hovered {
    _hovered = hovered;
    self.needsDisplay = YES;
}

- (void)mouseEntered:(NSEvent *)event {
    self.hovered = YES;
}

- (void)mouseExited:(NSEvent *)event {
    self.hovered = NO;
}

- (NSView *)hitTest:(NSPoint)point {
    // 子视图只负责展示，点击统一由卡片处理
    return [super hitTest:point] ? self : nil;
}

- (NSRect)focusRingMaskBounds {
    return self.bounds;
}

- (void)drawFocusRingMask {
    [[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:kCornerRadius yRadius:kCornerRadius] fill];
}

@end
