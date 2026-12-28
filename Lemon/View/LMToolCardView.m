//
//  LMToolCardView.m
//  Lemon
//

#import "LMToolCardView.h"
#import <Masonry/Masonry.h>
#import <QMCoreFunction/NSColor+Extension.h>

#define CARD_ACCENT_COLOR [NSColor colorWithHex:0xF9A53C]
static const CGFloat kCardPadding = 24;
static const CGFloat kIconInset = 7;    // 图标素材自带的透明边距，抵消后才能与文字左对齐

#pragma mark - 用量条

@interface LMUsageBarView : NSView
@property (nonatomic, assign) double progress;
@end

@implementation LMUsageBarView

- (void)setProgress:(double)progress {
    _progress = MAX(0, MIN(1, progress));
    self.needsDisplay = YES;
}

- (void)drawRect:(NSRect)dirtyRect {
    CGFloat radius = NSHeight(self.bounds) / 2;
    [[NSColor colorNamed:@"small_btn_border_color"] setFill];
    [[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:radius yRadius:radius] fill];
    if (self.progress <= 0) {
        return;
    }
    NSRect used = self.bounds;
    used.size.width = MAX(NSHeight(used), NSWidth(used) * self.progress);
    [CARD_ACCENT_COLOR setFill];
    [[NSBezierPath bezierPathWithRoundedRect:used xRadius:radius yRadius:radius] fill];
}

@end

#pragma mark - 卡片

@interface LMToolCardView ()
@property (nonatomic, strong) LMUsageBarView *usageBar;
@property (nonatomic, strong) NSTextField *usedLabel;
@property (nonatomic, strong) NSTextField *freeLabel;
@property (nonatomic, assign) BOOL hovered;
@end

@implementation LMToolCardView

- (instancetype)initWithToolModel:(ToolModel *)toolModel wide:(BOOL)wide {
    self = [super initWithFrame:NSZeroRect];
    if (self) {
        _toolModel = toolModel;
        self.bordered = NO;
        self.title = @"";
        [self setButtonType:NSButtonTypeMomentaryChange];
        self.wantsLayer = YES;
        self.accessibilityLabel = toolModel.toolName;
        self.accessibilityHelp = toolModel.toolDesc;
        [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect
                                                           options:NSTrackingMouseEnteredAndExited | NSTrackingActiveInKeyWindow | NSTrackingInVisibleRect
                                                             owner:self
                                                          userInfo:nil]];
        [self setupViewsWide:wide];
    }
    return self;
}

- (NSTextField *)addLabel:(NSString *)text size:(CGFloat)size color:(NSColor *)color {
    NSTextField *label = [NSTextField wrappingLabelWithString:text];
    label.selectable = NO;
    label.font = [NSFont systemFontOfSize:size];
    label.textColor = color;
    [self addSubview:label];
    return label;
}

- (void)setupViewsWide:(BOOL)wide {
    NSColor *descColor = [NSColor colorWithHex:0x94979B];
    NSImageView *iconView = [NSImageView imageViewWithImage:[NSImage imageNamed:self.toolModel.toolPicName]];
    [self addSubview:iconView];
    NSTextField *titleLabel = [self addLabel:self.toolModel.toolName size:16 color:[NSColor colorNamed:@"title_color"]];
    NSTextField *descLabel = [self addLabel:self.toolModel.toolDesc size:13 color:descColor];

    [iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.equalTo(@52);
        make.left.top.equalTo(self).offset(kCardPadding - kIconInset);
    }];

    if (!wide) {
        [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self).offset(kCardPadding);
            make.right.equalTo(self).offset(-kCardPadding);
            make.bottom.equalTo(self).offset(-kCardPadding);
        }];
        [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(descLabel);
            make.bottom.equalTo(descLabel.mas_top).offset(-4);
        }];
        return;
    }

    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconView.mas_right).offset(12);
        make.top.equalTo(iconView).offset(5);
    }];
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(titleLabel);
        make.top.equalTo(titleLabel.mas_bottom).offset(4);
    }];

    self.usedLabel = [self addLabel:@"" size:12 color:descColor];
    self.freeLabel = [self addLabel:@"" size:24 color:[NSColor colorNamed:@"title_color"]];
    self.usageBar = [[LMUsageBarView alloc] init];
    [self addSubview:self.usageBar];
    [self.usedLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(kCardPadding);
        make.bottom.equalTo(self).offset(-kCardPadding);
    }];
    [self.freeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self).offset(-kCardPadding);
        make.centerY.equalTo(iconView);
    }];
    [self.usageBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(kCardPadding);
        make.right.equalTo(self).offset(-kCardPadding);
        make.bottom.equalTo(self.usedLabel.mas_top).offset(-10);
        make.height.equalTo(@8);
    }];
}

- (void)setUsedBytes:(long long)usedBytes totalBytes:(long long)totalBytes {
    if (totalBytes <= 0) {
        return;
    }
    NSString *(^sizeString)(long long) = ^(long long bytes) {
        return [NSByteCountFormatter stringFromByteCount:bytes countStyle:NSByteCountFormatterCountStyleFile];
    };
    self.usageBar.progress = (double)usedBytes / totalBytes;
    self.usedLabel.stringValue = [NSString stringWithFormat:NSLocalizedString(@"已用 %@ / 共 %@", nil), sizeString(usedBytes), sizeString(totalBytes)];
    self.freeLabel.stringValue = [NSString stringWithFormat:NSLocalizedString(@"可用 %@", nil), sizeString(totalBytes - usedBytes)];
    self.accessibilityValueDescription = self.usedLabel.stringValue;
}

#pragma mark - 外观

- (BOOL)wantsUpdateLayer {
    return YES;
}

- (void)updateLayer {
    self.layer.cornerRadius = 10;
    self.layer.borderWidth = 1;
    self.layer.backgroundColor = [NSColor colorNamed:@"tool_card_bg_color"].CGColor;
    self.layer.borderColor = (self.hovered ? CARD_ACCENT_COLOR : [NSColor clearColor]).CGColor;
    self.layer.opacity = self.highlighted ? 0.6 : 1;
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
    [[NSBezierPath bezierPathWithRoundedRect:self.bounds xRadius:10 yRadius:10] fill];
}

@end
