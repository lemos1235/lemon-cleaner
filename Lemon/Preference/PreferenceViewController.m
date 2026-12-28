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
#import <QMUICommon/LMToolIcon.h>
#import <QMUICommon/SharedPrefrenceManager.h>

#define DOCK_ON_OFF_STATE @"dock_on_off_state"
#define NEED_RELAUNCH_APP @"need_relaunch_app"

@interface PreferenceViewController ()
@property (strong) NSPopUpButton *dockButton;       // tag: 1 最小化到 Dock，0 直接退出
@property (strong) NSPopUpButton *languageButton;   // tag: 1 中文，0 英文
@property (strong) NSPopUpButton *themeButton;      // tag: V_LIGHT_MODE / V_DARK_MODE / V_FOLLOW_SYSTEM
@end

@implementation PreferenceViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 529, 262)];
}

- (void)viewDidLoad {
    [super viewDidLoad];

    NSTextField *windowTitle = [NSTextField labelWithString:NSLocalizedString(@"偏好设置", nil)];
    windowTitle.font = [NSFont systemFontOfSize:15 weight:NSFontWeightSemibold];
    [self.view addSubview:windowTitle];
    [windowTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.top.equalTo(self.view).offset(12);
    }];

    self.dockButton = [self popUpWithItems:@[@"最小化到程序坞（Dock栏），不退出程序", @"直接退出程序"] tags:@[@1, @0] action:@selector(changeDock:)];
    self.languageButton = [self popUpWithItems:@[@"简体中文", @"English"] tags:@[@1, @0] action:@selector(changeLanguage:)];
    self.themeButton = [self popUpWithItems:@[@"浅色主题", @"深色主题", @"跟随系统"] tags:@[@V_LIGHT_MODE, @V_DARK_MODE, @V_FOLLOW_SYSTEM] action:@selector(changeTheme:)];

    NSBox *card = [[NSBox alloc] init];
    card.boxType = NSBoxCustom;
    card.borderWidth = 0;
    card.cornerRadius = 12;
    card.fillColor = [NSColor colorNamed:@"tool_panel_bg_color" bundle:[NSBundle bundleForClass:[LMToolIcon class]]];
    [self.view addSubview:card];
    [card mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(52);
        make.left.equalTo(self.view).offset(24);
        make.right.bottom.equalTo(self.view).offset(-24);
    }];
    NSStackView *rows = [NSStackView stackViewWithViews:@[[self rowWithTitle:@"关闭主面板" control:self.dockButton], [self divider],
                                                          [self rowWithTitle:@"语言设置" control:self.languageButton], [self divider],
                                                          [self rowWithTitle:@"主题设置" control:self.themeButton]]];
    rows.orientation = NSUserInterfaceLayoutOrientationVertical;
    rows.spacing = 0;
    [card addSubview:rows];
    [rows mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(card).offset(16);
        make.right.equalTo(card).offset(-16);
        make.centerY.equalTo(card);
    }];
    for (NSView *row in rows.arrangedSubviews) {
        [row mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(rows);
        }];
    }

    [self refreshButtons];
}

#pragma mark - build view

- (NSPopUpButton *)popUpWithItems:(NSArray<NSString *> *)keys tags:(NSArray<NSNumber *> *)tags action:(SEL)action {
    NSPopUpButton *button = [[NSPopUpButton alloc] initWithFrame:NSZeroRect pullsDown:NO];
    [keys enumerateObjectsUsingBlock:^(NSString *key, NSUInteger index, BOOL *stop) {
        [button addItemWithTitle:NSLocalizedString(key, nil)];
        button.lastItem.tag = tags[index].integerValue;
    }];
    button.target = self;
    button.action = action;
    return button;
}

- (NSView *)rowWithTitle:(NSString *)key control:(NSView *)control {
    NSView *row = [[NSView alloc] init];
    NSTextField *label = [NSTextField labelWithString:NSLocalizedString(key, nil)];
    label.font = [NSFont systemFontOfSize:13];
    [row addSubview:label];
    [row addSubview:control];
    [row mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(@54);
    }];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.centerY.equalTo(row);
    }];
    [control mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.centerY.equalTo(row);
    }];
    return row;
}

- (NSView *)divider {
    NSBox *divider = [[NSBox alloc] init];
    divider.boxType = NSBoxSeparator;
    return divider;
}

#pragma mark - state

- (NSInteger)currentLanguageTag {
    return [LanguageHelper getCurrentSystemLanguageType] == SystemLanguageTypeChinese ? 1 : 0;
}

- (void)refreshButtons {
    [self.dockButton selectItemWithTag:[SharedPrefrenceManager getBool:DOCK_ON_OFF_STATE] ? 1 : 0];
    [self.languageButton selectItemWithTag:[self currentLanguageTag]];
    [self.themeButton selectItemWithTag:[[NSUserDefaults standardUserDefaults] integerForKey:K_THEME_MODE_SETTED]];
}

#pragma mark - actions

- (void)changeDock:(NSPopUpButton *)sender {
    [SharedPrefrenceManager putBool:sender.selectedTag == 1 withKey:DOCK_ON_OFF_STATE];
    [self refreshButtons];
}

- (void)changeTheme:(NSPopUpButton *)sender {
    NSAppearance *appearance = nil;
    if (sender.selectedTag == V_LIGHT_MODE) {
        appearance = [NSAppearance appearanceNamed:NSAppearanceNameAqua];
    } else if (sender.selectedTag == V_DARK_MODE) {
        appearance = [NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
    }
    [NSApp setAppearance:appearance];
    [[NSUserDefaults standardUserDefaults] setInteger:sender.selectedTag forKey:K_THEME_MODE_SETTED];
    [self refreshButtons];
}

- (void)changeLanguage:(NSPopUpButton *)sender {
    if (sender.selectedTag == [self currentLanguageTag]) {
        return;
    }
    NSString *language = sender.selectedTag == 1 ? @"zh-Hans" : @"en";
    [self refreshButtons];  // 确认重启之前恢复原来的选中项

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
