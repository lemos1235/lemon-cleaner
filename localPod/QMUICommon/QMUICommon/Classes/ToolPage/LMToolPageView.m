//
//  LMToolPageView.m
//  QMUICommon
//

#import "LMToolPageView.h"
#import <Masonry/Masonry.h>

static const CGFloat kIconSize = 88;
static const CGFloat kTextWidth = 520;

@interface LMToolPageView ()
@property (nonatomic, strong) NSStackView *stackView;
@end

@implementation LMToolPageView

- (instancetype)initWithIcon:(LMToolIconKind)icon title:(NSString *)title desc:(NSString *)desc {
    self = [super initWithFrame:NSZeroRect];
    if (self) {
        NSImageView *iconView = [NSImageView imageViewWithImage:[LMToolIcon imageWithKind:icon size:kIconSize]];
        _titleLabel = [self labelWithText:title font:[NSFont systemFontOfSize:26 weight:NSFontWeightSemibold] color:NSColor.labelColor];
        _descLabel = [self labelWithText:desc font:[NSFont systemFontOfSize:14] color:NSColor.secondaryLabelColor];

        self.stackView = [NSStackView stackViewWithViews:@[iconView, _titleLabel, _descLabel]];
        self.stackView.orientation = NSUserInterfaceLayoutOrientationVertical;
        self.stackView.alignment = NSLayoutAttributeCenterX;
        self.stackView.spacing = 28;
        [self.stackView setCustomSpacing:24 afterView:iconView];
        [self.stackView setCustomSpacing:8 afterView:_titleLabel];
        [self addSubview:self.stackView];
        [self.stackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.centerY.equalTo(self);
        }];
    }
    return self;
}

- (NSTextField *)labelWithText:(NSString *)text font:(NSFont *)font color:(NSColor *)color {
    NSTextField *label = [NSTextField labelWithString:text ?: @""];
    label.font = font;
    label.textColor = color;
    label.alignment = NSTextAlignmentCenter;
    label.lineBreakMode = NSLineBreakByTruncatingMiddle;
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(@(kTextWidth));
    }];
    return label;
}

- (void)addView:(NSView *)view size:(NSSize)size {
    [self.stackView addArrangedSubview:view];
    [view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(@(size.width));
        make.height.equalTo(@(size.height));
    }];
}

- (QMProgressView *)addProgressView {
    // 内部图层按初始 frame 创建，尺寸要与约束一致
    QMProgressView *progressView = [[QMProgressView alloc] initWithFrame:NSMakeRect(0, 0, 320, 6)];
    [self addView:progressView size:progressView.frame.size];
    return progressView;
}

- (LMButton *)addPrimaryButtonWithTitle:(NSString *)title target:(id)target action:(SEL)action {
    LMButton *button = [LMButton buttonWithTitle:title target:target action:action];
    [self addView:button size:NSMakeSize(200, 44)];
    return button;
}

- (LMBorderButton *)addSecondaryButtonWithTitle:(NSString *)title target:(id)target action:(SEL)action {
    LMBorderButton *button = [LMBorderButton buttonWithTitle:title target:target action:action];
    [self addView:button size:NSMakeSize(92, 28)];
    return button;
}

- (void)addCardWithView:(NSView *)view size:(NSSize)size {
    NSBox *card = [[NSBox alloc] init];
    card.boxType = NSBoxCustom;
    card.borderWidth = 0;
    card.cornerRadius = 12;
    card.fillColor = [NSColor colorNamed:@"tool_panel_bg_color" bundle:[NSBundle bundleForClass:[LMToolPageView class]]];
    [card addSubview:view];
    [view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(card);
        make.width.equalTo(@(size.width));
        make.height.equalTo(@(size.height));
    }];
    [self addView:card size:NSMakeSize(size.width + 40, size.height + 24)];
}

- (void)showInView:(NSView *)view {
    [view addSubview:self];
    [self mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(view);
    }];
}

@end
