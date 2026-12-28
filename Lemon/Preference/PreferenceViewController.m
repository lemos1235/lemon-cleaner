//
//  PreferenceViewController.m
//  Lemon
//

//  Copyright © 2018 Tencent. All rights reserved.
//

#import "PreferenceViewController.h"
#import "LemonDaemonConst.h"
#import <Masonry/Masonry.h>
#import <QMCoreFunction/LanguageHelper.h>
#import <QMUICommon/LMAppThemeHelper.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMUICommon/SharedPrefrenceManager.h>

#define DOCK_ON_OFF_STATE @"dock_on_off_state"
#define NEED_RELAUNCH_APP @"need_relaunch_app"

@interface PreferenceViewController ()
@property (strong) NSArray<NSButton *> *dockButtons;      // tag: 1 最小化到 Dock，0 直接退出
@property (strong) NSArray<NSButton *> *languageButtons;  // tag: SystemLanguageType
@property (strong) NSArray<NSButton *> *themeButtons;     // tag: V_LIGHT_MODE / V_DARK_MODE / V_FOLLOW_SYSTEM
@property (strong) NSArray<NSView *> *dividers;
@end

@implementation PreferenceViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 529, 300)];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    NSTextField *windowTitle = [self labelWithKey:@"偏好设置" size:16];
    [self.view addSubview:windowTitle];
    [windowTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.top.equalTo(self.view).offset(12);
    }];

    self.dockButtons = @[[self radioWithKey:@"最小化到程序坞（Dock栏），不退出程序" tag:1 action:@selector(changeDock:)],
                         [self radioWithKey:@"直接退出程序" tag:0 action:@selector(changeDock:)]];
    self.languageButtons = @[[self radioWithKey:@"简体中文" tag:1 action:@selector(changeLanguage:)],
                             [self radioWithKey:@"English" tag:0 action:@selector(changeLanguage:)]];
    self.themeButtons = @[[self radioWithKey:@"浅色主题" tag:V_LIGHT_MODE action:@selector(changeTheme:)],
                          [self radioWithKey:@"深色主题" tag:V_DARK_MODE action:@selector(changeTheme:)],
                          [self radioWithKey:@"跟随系统" tag:V_FOLLOW_SYSTEM action:@selector(changeTheme:)]];

    NSView *dockDivider = [self divider];
    NSView *languageDivider = [self divider];
    self.dividers = @[dockDivider, languageDivider];

    NSView *last = [self addSection:@"关闭主面板" buttons:self.dockButtons vertical:YES below:windowTitle offset:24];
    last = [self addDivider:dockDivider below:last];
    last = [self addSection:@"语言设置" buttons:self.languageButtons vertical:NO below:last offset:18];
    last = [self addDivider:languageDivider below:last];
    [self addSection:@"主题设置" buttons:self.themeButtons vertical:NO below:last offset:18];

    [self refreshButtons];
}

- (void)viewWillLayout {
    [super viewWillLayout];
    for (NSView *divider in self.dividers) {
        [LMAppThemeHelper setDivideLineColorFor:divider];
    }
}

#pragma mark - build view

- (NSTextField *)labelWithKey:(NSString *)key size:(CGFloat)size {
    NSTextField *label = [NSTextField labelWithString:NSLocalizedString(key, nil)];
    label.font = [NSFont systemFontOfSize:size];
    label.textColor = [LMAppThemeHelper getTitleColor];
    return label;
}

- (NSButton *)radioWithKey:(NSString *)key tag:(NSInteger)tag action:(SEL)action {
    NSButton *button = [NSButton radioButtonWithTitle:NSLocalizedString(key, nil) target:self action:action];
    button.font = [NSFontHelper getLightSystemFont:12];
    button.tag = tag;
    return button;
}

- (NSView *)divider {
    NSView *divider = [[NSView alloc] init];
    divider.wantsLayer = YES;
    return divider;
}

- (NSView *)addDivider:(NSView *)divider below:(NSView *)above {
    [self.view addSubview:divider];
    [divider mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(above.mas_bottom).offset(18);
        make.left.equalTo(self.view).offset(24);
        make.right.equalTo(self.view).offset(-24);
        make.height.equalTo(@1);
    }];
    return divider;
}

- (NSView *)addSection:(NSString *)titleKey buttons:(NSArray<NSButton *> *)buttons vertical:(BOOL)vertical below:(NSView *)above offset:(CGFloat)offset {
    // 单选按钮按「同一父视图 + 同一 action」互斥，每组的 action 不同，互不影响
    NSTextField *title = [self labelWithKey:titleKey size:14];
    [self.view addSubview:title];
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(above.mas_bottom).offset(offset);
        make.left.equalTo(self.view).offset(24);
    }];

    NSStackView *stack = [NSStackView stackViewWithViews:buttons];
    stack.orientation = vertical ? NSUserInterfaceLayoutOrientationVertical : NSUserInterfaceLayoutOrientationHorizontal;
    stack.alignment = vertical ? NSLayoutAttributeLeading : NSLayoutAttributeCenterY;
    stack.spacing = vertical ? 8 : 24;
    [self.view addSubview:stack];
    [stack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(title.mas_bottom).offset(10);
        make.left.equalTo(title);
    }];
    return stack;
}

#pragma mark - state

- (void)select:(NSInteger)tag in:(NSArray<NSButton *> *)buttons {
    for (NSButton *button in buttons) {
        button.state = button.tag == tag ? NSControlStateValueOn : NSControlStateValueOff;
    }
}

- (NSInteger)currentLanguageTag {
    return [LanguageHelper getCurrentSystemLanguageType] == SystemLanguageTypeChinese ? 1 : 0;
}

- (void)refreshButtons {
    [self select:[SharedPrefrenceManager getBool:DOCK_ON_OFF_STATE] ? 1 : 0 in:self.dockButtons];
    [self select:[self currentLanguageTag] in:self.languageButtons];
    [self select:[[NSUserDefaults standardUserDefaults] integerForKey:K_THEME_MODE_SETTED] in:self.themeButtons];
}

#pragma mark - actions

- (void)changeDock:(NSButton *)sender {
    [SharedPrefrenceManager putBool:sender.tag == 1 withKey:DOCK_ON_OFF_STATE];
    [self refreshButtons];
}

- (void)changeTheme:(NSButton *)sender {
    NSAppearance *appearance = nil;
    if (sender.tag == V_LIGHT_MODE) {
        appearance = [NSAppearance appearanceNamed:NSAppearanceNameAqua];
    } else if (sender.tag == V_DARK_MODE) {
        appearance = [NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
    }
    [NSApp setAppearance:appearance];
    [[NSUserDefaults standardUserDefaults] setInteger:sender.tag forKey:K_THEME_MODE_SETTED];
    [self refreshButtons];
}

- (void)changeLanguage:(NSButton *)sender {
    if (sender.tag == [self currentLanguageTag]) {
        return;
    }
    NSString *language = sender.tag == 1 ? @"zh-Hans" : @"en";
    [self refreshButtons];  // 确认重启之前保持原来的选中状态

    NSAlert *alert = [[NSAlert alloc] init];
    alert.alertStyle = NSAlertStyleInformational;
    alert.messageText = NSLocalizedString(@"Lemon将会自动重启，重启后语言切换生效。", nil);
    alert.informativeText = NSLocalizedString(@"无需重启系统，仅重启Lemon应用。", nil);
    [alert addButtonWithTitle:NSLocalizedString(@"好的", nil)];
    [alert addButtonWithTitle:NSLocalizedString(@"取消", nil)];
    [alert beginSheetModalForWindow:self.view.window completionHandler:^(NSModalResponse returnCode) {
        if (returnCode == NSAlertFirstButtonReturn) {
            [LanguageHelper setCurrentUserLanguage:language];
            [[NSNotificationCenter defaultCenter] postNotificationName:NEED_RELAUNCH_APP object:nil];
        }
    }];
}

@end
