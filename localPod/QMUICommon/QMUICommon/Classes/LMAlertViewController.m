//
//  LMAlertViewController.m
//  Lemon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import "LMAlertViewController.h"
#import "LMToolIcon.h"
#import "LMButton.h"
#import "LMBorderButton.h"
#import <Masonry/Masonry.h>

static const CGFloat kWidth = 440;
static const CGFloat kPadding = 24;
static const CGFloat kIconSize = 52;

@interface LMAlertViewController ()
@property (nonatomic, weak) NSWindow *parentWindow;
@end

@implementation LMAlertViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, kWidth, 160)];
    self.view.wantsLayer = YES;
    self.view.layer.cornerRadius = 12;
    self.view.layer.masksToBounds = YES;

    NSImageView *iconView = [NSImageView imageViewWithImage:[LMToolIcon imageWithKind:LMToolIconPermission size:kIconSize]];
    _titleLabel = [self labelWithFont:[NSFont systemFontOfSize:15 weight:NSFontWeightSemibold] color:NSColor.labelColor];
    _descLabel = [self labelWithFont:[NSFont systemFontOfSize:13] color:NSColor.secondaryLabelColor];
    _okButton = [LMButton buttonWithTitle:@"" target:self action:@selector(onOkButtonClicked)];
    _okButton.keyEquivalent = @"\r";
    _cancelButton = [LMBorderButton buttonWithTitle:@"" target:self action:@selector(closeWindow)];
    _cancelButton.keyEquivalent = @"\e";
    for (NSView *view in @[iconView, _titleLabel, _descLabel, _cancelButton, _okButton]) {
        [self.view addSubview:view];
    }

    [self.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(@(kWidth));
    }];
    [iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(self.view).offset(kPadding);
        make.width.height.equalTo(@(kIconSize));
    }];
    [_titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconView.mas_right).offset(16);
        make.right.equalTo(self.view).offset(-kPadding);
        make.top.equalTo(iconView).offset(2);
    }];
    [_descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self->_titleLabel);
        make.top.equalTo(self->_titleLabel.mas_bottom).offset(6);
    }];
    [_okButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.greaterThanOrEqualTo(@96);
        make.height.equalTo(@30);
        make.right.bottom.equalTo(self.view).offset(-kPadding);
        make.top.equalTo(self->_descLabel.mas_bottom).offset(24);
    }];
    [_cancelButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.greaterThanOrEqualTo(@96);
        make.height.centerY.equalTo(self->_okButton);
        make.right.equalTo(self->_okButton.mas_left).offset(-10);
    }];
}

- (NSTextField *)labelWithFont:(NSFont *)font color:(NSColor *)color {
    NSTextField *label = [NSTextField wrappingLabelWithString:@""];
    label.selectable = NO;
    label.font = font;
    label.textColor = color;
    label.preferredMaxLayoutWidth = kWidth - kPadding * 2 - kIconSize - 16;
    return label;
}

- (void)viewWillAppear {
    [super viewWillAppear];
    NSWindow *window = self.view.window;
    window.styleMask = NSWindowStyleMaskFullSizeContentView;
    window.opaque = NO;
    window.backgroundColor = NSColor.clearColor;

    NSSize size = self.view.fittingSize;
    NSRect parentFrame = self.parentWindow ? self.parentWindow.frame : window.screen.frame;
    [window setFrame:NSMakeRect(NSMidX(parentFrame) - size.width / 2, NSMidY(parentFrame) - size.height / 2, size.width, size.height) display:YES];
}

- (void)showAlertViewAsModalStypeAt:(NSViewController *)viewController {
    self.parentWindow = viewController.view.window;
    [viewController presentViewControllerAsModalWindow:self];
}

- (void)onOkButtonClicked {
    if (self.okButtonCallback) {
        self.okButtonCallback();
    }
    [self closeWindow];
}

- (void)closeWindow {
    [self.view.window close];
}

@end
