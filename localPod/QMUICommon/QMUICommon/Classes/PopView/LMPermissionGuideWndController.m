//
//  LMPermissionGuideWndController.m
//  QMUICommon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import "LMPermissionGuideWndController.h"
#import "LMToolIcon.h"
#import "LMButton.h"
#import "LMBorderButton.h"
#import "LMAppThemeHelper.h"
#import <Masonry/Masonry.h>
#import <QMCoreFunction/QMFullDiskAccessManager.h>

static const CGFloat kWidth = 520;
static const CGFloat kPadding = 28;

@interface LMPermissionGuideWndController () <NSWindowDelegate>
@property (nonatomic, strong) LMButton *actionButton;
@property (nonatomic, strong) LMBorderButton *cancelButton;
@property (nonatomic, assign) BOOL finished;
@property (nonatomic, assign) BOOL modal;
@end

static LMPermissionGuideWndController *fullDiskAccessGuide;

@implementation LMPermissionGuideWndController

- (instancetype)initWithTitle:(NSString *)title desc:(NSString *)desc steps:(NSArray<NSString *> *)steps {
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, kWidth, 360)
                                                   styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskFullSizeContentView
                                                     backing:NSBackingStoreBuffered
                                                       defer:YES];
    self = [super initWithWindow:window];
    if (self) {
        window.titleVisibility = NSWindowTitleHidden;
        window.titlebarAppearsTransparent = YES;
        window.movableByWindowBackground = YES;
        window.releasedWhenClosed = NO;
        window.backgroundColor = [LMAppThemeHelper getMainBgColor];
        window.delegate = self;
        [window standardWindowButton:NSWindowMiniaturizeButton].hidden = YES;
        [window standardWindowButton:NSWindowZoomButton].hidden = YES;
        [self setupViewsWithTitle:title desc:desc steps:steps];
        self.finished = NO;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshState) name:NSApplicationDidBecomeActiveNotification object:nil];
    }
    return self;
}

+ (NSString *)localized:(NSString *)key {
    return NSLocalizedStringFromTableInBundle(key, nil, [NSBundle bundleForClass:[LMPermissionGuideWndController class]], nil);
}

#pragma mark - 布局

- (NSTextField *)labelWithText:(NSString *)text font:(NSFont *)font color:(NSColor *)color width:(CGFloat)width {
    NSTextField *label = [NSTextField wrappingLabelWithString:text];
    label.selectable = NO;
    label.font = font;
    label.textColor = color;
    label.preferredMaxLayoutWidth = width;
    return label;
}

- (NSView *)stepViewWithNumber:(NSUInteger)number text:(NSString *)text {
    NSView *row = [[NSView alloc] init];
    NSImage *image = [NSImage imageWithSystemSymbolName:[NSString stringWithFormat:@"%lu.circle.fill", number] accessibilityDescription:nil];
    NSImageView *numberView = [NSImageView imageViewWithImage:[image imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPointSize:19 weight:NSFontWeightMedium]]];
    numberView.contentTintColor = [NSColor colorWithHex:0x3B82F6];
    CGFloat textWidth = kWidth - kPadding * 2 - 16 * 2 - 24 - 12;
    NSTextField *label = [self labelWithText:text font:[NSFont systemFontOfSize:13] color:NSColor.labelColor width:textWidth];
    [row addSubview:numberView];
    [row addSubview:label];
    [numberView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(row);
        make.width.height.equalTo(@24);
    }];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(numberView.mas_right).offset(12);
        make.top.equalTo(row).offset(4);
        make.width.equalTo(@(textWidth));
        make.right.equalTo(row);
        make.bottom.equalTo(row).offset(-4);
    }];
    return row;
}

- (void)setupViewsWithTitle:(NSString *)title desc:(NSString *)desc steps:(NSArray<NSString *> *)steps {
    NSView *content = self.window.contentView;
    CGFloat textWidth = kWidth - kPadding * 2 - 52 - 16;
    NSImageView *iconView = [NSImageView imageViewWithImage:[LMToolIcon imageWithKind:LMToolIconPermission size:52]];
    NSTextField *titleLabel = [self labelWithText:title font:[NSFont systemFontOfSize:17 weight:NSFontWeightSemibold] color:NSColor.labelColor width:textWidth];
    NSTextField *descLabel = [self labelWithText:desc font:[NSFont systemFontOfSize:13] color:NSColor.secondaryLabelColor width:textWidth];

    NSMutableArray<NSView *> *stepViews = [NSMutableArray array];
    for (NSString *step in steps) {
        [stepViews addObject:[self stepViewWithNumber:stepViews.count + 1 text:step]];
    }
    NSStackView *stepStack = [NSStackView stackViewWithViews:stepViews];
    stepStack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stepStack.alignment = NSLayoutAttributeLeading;
    stepStack.spacing = 12;
    NSBox *card = [[NSBox alloc] init];
    card.boxType = NSBoxCustom;
    card.borderWidth = 0;
    card.cornerRadius = 12;
    card.fillColor = [NSColor colorNamed:@"tool_panel_bg_color" bundle:[NSBundle bundleForClass:[LMPermissionGuideWndController class]]];
    [card addSubview:stepStack];

    self.actionButton = [LMButton buttonWithTitle:@"" target:self action:@selector(clickAction)];
    self.actionButton.keyEquivalent = @"\r";
    self.cancelButton = [LMBorderButton buttonWithTitle:[self.class localized:@"LMPermissionGuideViewController_setupViews_cancelButton"] target:self action:@selector(close)];
    self.cancelButton.keyEquivalent = @"\e";
    for (NSView *view in @[iconView, titleLabel, descLabel, card, self.cancelButton, self.actionButton]) {
        [content addSubview:view];
    }

    self.window.initialFirstResponder = self.actionButton;

    [content mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(@(kWidth));
    }];
    [iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(content).offset(kPadding);
        make.top.equalTo(content).offset(44);
        make.width.height.equalTo(@52);
    }];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconView.mas_right).offset(16);
        make.right.equalTo(content).offset(-kPadding);
        make.top.equalTo(iconView).offset(2);
    }];
    [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(titleLabel);
        make.top.equalTo(titleLabel.mas_bottom).offset(5);
    }];
    [card mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(content).offset(kPadding);
        make.right.equalTo(content).offset(-kPadding);
        make.top.greaterThanOrEqualTo(iconView.mas_bottom).offset(20);
        make.top.equalTo(descLabel.mas_bottom).offset(20).priorityHigh();
    }];
    [stepStack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(card).insets(NSEdgeInsetsMake(16, 16, 16, 16));
    }];
    [self.actionButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.greaterThanOrEqualTo(@112);
        make.height.equalTo(@30);
        make.top.equalTo(card.mas_bottom).offset(24);
        make.right.bottom.equalTo(content).offset(-kPadding);
    }];
    [self.cancelButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.greaterThanOrEqualTo(@92);
        make.height.centerY.equalTo(self.actionButton);
        make.right.equalTo(self.actionButton.mas_left).offset(-10);
    }];
}

#pragma mark - 状态

- (void)setFinished:(BOOL)finished {
    _finished = finished;
    self.cancelButton.hidden = finished;
    self.actionButton.title = [self.class localized:finished ? @"LMPermissionGuideViewController_setupViews_okBtn_finish"
                                                             : @"LMPermissionGuideViewController_setupViews_okBtn_get_permission"];
}

- (void)refreshState {
    if (self.isGranted) {
        self.finished = self.isGranted();
    }
}

- (void)clickAction {
    if (self.finished) {
        if (self.finishAction) {
            self.finishAction();
        }
        [self close];
        return;
    }
    if (self.settingAction) {
        self.settingAction();
    }
    if (!self.isGranted) {
        self.finished = YES;
    }
}

#pragma mark - 显示

- (void)centerOnWindow:(NSWindow *)window {
    NSRect target = window ? window.frame : NSScreen.mainScreen.visibleFrame;
    [self.window layoutIfNeeded];
    [self.window setContentSize:self.window.contentView.fittingSize];
    NSSize size = self.window.frame.size;
    [self.window setFrameOrigin:NSMakePoint(NSMidX(target) - size.width / 2, NSMidY(target) - size.height / 2)];
}

- (void)runModalCenteredOnWindow:(NSWindow *)window {
    self.finished = NO;
    [self refreshState];
    [self centerOnWindow:window];
    self.modal = YES;
    [NSApp runModalForWindow:self.window];
    self.modal = NO;
}

- (void)windowWillClose:(NSNotification *)notification {
    if (self.modal) {
        [NSApp stopModal];
    }
}

+ (void)showFullDiskAccessGuideCenteredOnWindow:(NSWindow *)window {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        LMPermissionGuideWndController *guide = [[self alloc] initWithTitle:[self localized:@"FullDiskAccess_guide_title"]
                                                                       desc:[self localized:@"FullDiskAccess_guide_desc"]
                                                                      steps:@[[self localized:@"FullDiskAccess_guide_step1"],
                                                                              [self localized:@"FullDiskAccess_guide_step2"],
                                                                              [self localized:@"FullDiskAccess_guide_step3"]]];
        guide.settingAction = ^{
            [QMFullDiskAccessManager openFullDiskAuthPrefreence];
        };
        guide.isGranted = ^BOOL{
            return [QMFullDiskAccessManager getFullDiskAuthorationStatus] == QMFullDiskAuthorationStatusAuthorized;
        };
        fullDiskAccessGuide = guide;
    });
    [fullDiskAccessGuide refreshState];
    if (!fullDiskAccessGuide.window.visible) {
        [fullDiskAccessGuide centerOnWindow:window];
    }
    [fullDiskAccessGuide.window makeKeyAndOrderFront:nil];
}

+ (void)closeFullDiskAccessGuide {
    [fullDiskAccessGuide close];
}

@end
