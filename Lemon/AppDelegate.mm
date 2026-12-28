//
//  AppDelegate.m
//  Lemon
//

//  Copyright © 2018  Tencent. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "AppDelegate.h"
#import "LemonMainWndController.h"
#import "PreferenceWindowController.h"
#import "LemonDaemonConst.h"
#import "PreLaunch.h"
#import <QMCoreFunction/QMDataCenter.h>
#import <QMCoreFunction/STPrivilegedTask.h>
#import <QMCoreFunction/LMDaemonStartupHelper.h>
#import <QMCoreFunction/MdlsToolsHelper.h>
#import <QMUICommon/SharedPrefrenceManager.h>
#import <QMUICommon/LMAppThemeHelper.h>

#define IS_INIT_PREFRENCE_CONFIGURERATION @"is_init_prefrence_configureration"
#define DOCK_ON_OFF_STATE @"dock_on_off_state"
#define NEED_RELAUNCH_APP @"need_relaunch_app"

@interface AppDelegate () {
    LemonMainWndController *mainWC;
    BOOL _appRelaunch;
}

@property (strong) PreferenceWindowController *prefWindowController;

@end

@implementation AppDelegate

#pragma mark - NSApplicationDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    [self redirectNSLog];
#ifdef DEBUG
    // 在 debug版, 使主线程的 unCaughtException 不被自动捕获,触发崩溃逻辑,方便定位问题.(默认逻辑不会崩溃,只是打印 log).
    [[NSUserDefaults standardUserDefaults] registerDefaults:@{ @"NSApplicationCrashOnExceptions": @YES }];
#endif
    [QMDataCenter defaultCenter];

    BOOL installAttempted = NO;
#ifndef DEBUG
    // 关键文件不存在、版本号或代码签名与已安装的不一致，则进行覆盖安装
    if ([PreLaunch needToInstall]) {
        [self installLemon];
        installAttempted = YES;
    }
    // 守护进程只信任 /Applications 里那份归 root 所有的 App，从别处启动时换成它
    if (![[[NSBundle mainBundle] bundlePath] isEqualToString:DEFAULT_APP_PATH] && ![PreLaunch needToInstall]) {
        [self switchToInstalledApp];
        return;
    }
#endif

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
#ifdef DEBUG
        // 守护进程只接受安装时登记的那个 App，Debug 包连不上是正常的，不要弹密码框
        int ret = [[LMDaemonStartupHelper shareInstance] waitForDaemon];
#else
        // 刚安装过就只等它就绪（失败时已经提示过，不再弹第二次密码框）；否则直接连接，极端情况兜底提权
        int ret = installAttempted ? [[LMDaemonStartupHelper shareInstance] waitForDaemon]
                                   : [[LMDaemonStartupHelper shareInstance] activeDaemon];
#endif
        NSLog(@"activeDaemon end, ret: %d, installAttempted: %d", ret, installAttempted);
    });

    if (![SharedPrefrenceManager getBool:IS_INIT_PREFRENCE_CONFIGURERATION]) {
        [SharedPrefrenceManager putBool:YES withKey:DOCK_ON_OFF_STATE];
        [SharedPrefrenceManager putBool:YES withKey:IS_INIT_PREFRENCE_CONFIGURERATION];
    }

    [[NSUserDefaults standardUserDefaults] setObject:@"WhenScrolling" forKey:@"AppleShowScrollBars"];
    [self updateTheme];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(relaunchApp) name:NEED_RELAUNCH_APP object:nil];

    mainWC = [[LemonMainWndController alloc] init];
    [self showMainWindow];
}

- (void)applicationWillTerminate:(NSNotification *)aNotification {
    if (_appRelaunch) {
        _appRelaunch = NO;
        [[NSWorkspace sharedWorkspace] launchApplicationAtURL:[[NSBundle mainBundle] bundleURL]
                                                      options:NSWorkspaceLaunchNewInstance
                                                configuration:@{}
                                                        error:NULL];
    }
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)flag {
    [self showMainWindow];
    return YES;
}

- (void)showMainWindow {
    [mainWC.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (void)relaunchApp {
    _appRelaunch = YES;
    [NSApp terminate:self];
}

// 设置应用主题
- (void)updateTheme {
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:K_THEME_MODE_SETTED]) {
        case V_LIGHT_MODE:
            [NSApp setAppearance:[NSAppearance appearanceNamed:NSAppearanceNameAqua]];
            break;
        case V_DARK_MODE:
            [NSApp setAppearance:[NSAppearance appearanceNamed:NSAppearanceNameDarkAqua]];
            break;
        case V_FOLLOW_SYSTEM:
            [NSApp setAppearance:nil];
            break;
        default:
            break;
    }
}

#pragma mark - install

- (void)installLemon {
    // 只能结束当前登录用户下的其他实例，其他用户的由 daemon 在覆盖安装时处理
    pid_t currentPid = [NSRunningApplication currentApplication].processIdentifier;
    for (NSRunningApplication *app in [NSRunningApplication runningApplicationsWithBundleIdentifier:MAIN_APP_BUNDLEID]) {
        if (app.processIdentifier != currentPid) {
            [app forceTerminate];
        }
    }

    int status = [PreLaunch startToInstall];
    NSLog(@"%s status: %d", __FUNCTION__, status);
    if (status == STPrivilegedAuthorizationError) {
        exit(0);
    }
    if (status != 0) {
        NSAlert *alert = [[NSAlert alloc] init];
        alert.alertStyle = NSAlertStyleWarning;
        alert.messageText = NSLocalizedString(@"守护进程安装失败", nil);
        alert.informativeText = [NSString stringWithFormat:NSLocalizedString(@"错误码 %d。需要管理员权限的清理项将无法使用，下次启动时会重新尝试安装。", nil), status];
        [alert runModal];
    }
}

- (void)switchToInstalledApp {
    NSWorkspaceOpenConfiguration *configuration = [NSWorkspaceOpenConfiguration configuration];
    configuration.createsNewApplicationInstance = YES;
    [[NSWorkspace sharedWorkspace] openApplicationAtURL:[NSURL fileURLWithPath:DEFAULT_APP_PATH]
                                          configuration:configuration
                                      completionHandler:^(NSRunningApplication *app, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error != nil) {
                NSLog(@"switchToInstalledApp failed: %@", error);
                [[NSAlert alertWithError:error] runModal];
            }
            [NSApp terminate:nil];
        });
    }];
}

#pragma mark - menu

- (IBAction)lemonPeference:(id)sender {
    if (!self.prefWindowController) {
        self.prefWindowController = [[PreferenceWindowController alloc] init];
    }
    [NSApp activateIgnoringOtherApps:YES];
    [self.prefWindowController.window makeKeyAndOrderFront:nil];
}

- (IBAction)about:(id)sender {
    [NSApp orderFrontStandardAboutPanel:sender];
}

#pragma mark - log

- (void)redirectNSLog {
    NSString *executablePath = [[NSBundle mainBundle] executablePath];
    // do not redirect in test mode
    if ([executablePath containsString:@"/Library"])
        return;

    NSString *logPath = [NSString stringWithFormat:@"%@/Library/Logs/%@.log", NSHomeDirectory(), executablePath.lastPathComponent];
    [MdlsToolsHelper redirectLogToFileAtPath:logPath forDays:7 maxSize:100];
}

@end
