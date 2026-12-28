//
//  PreLaunch.m
//  Lemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "PreLaunch.h"
#import "LemonDaemonConst.h"
#import "LMCodeIdentity.h"
#import "LMVersionHelper.h"
#import <QMCoreFunction/STPrivilegedTask.h>

@implementation PreLaunch

+ (BOOL)needToInstall
{
    NSString *supportPath = APP_SUPPORT_PATH;
    NSArray *checkPaths = @[[supportPath stringByAppendingPathComponent:DAEMON_APP_NAME],
                            [supportPath stringByAppendingPathComponent:APP_DATA_NAME],
                            [supportPath stringByAppendingPathComponent:INST_VERSION_NAME],
                            CLIENT_REQUIREMENT_PATH,
                            DAEMON_LAUNCHD_PATH,
                            DAEMON_UNINSTALL_LAUNCHD_PATH,
                            DEFAULT_APP_PATH];
    for (NSString *path in checkPaths) {
        if (![[NSFileManager defaultManager] fileExistsAtPath:path]) {
            NSLog(@"%s path not exist: %@", __FUNCTION__, path);
            return YES;
        }
    }

    NSString *installedVersion = [LMVersionHelper fullVersionFromVersionLogFile];
    NSString *currentVersion = [LMVersionHelper fullVersionFromBundle:[NSBundle mainBundle]];
    if (![currentVersion isEqualToString:installedVersion]) {
        NSLog(@"%s version changed: %@ -> %@", __FUNCTION__, installedVersion, currentVersion);
        return YES;
    }

    // 版本号没变但重新编译过，cdhash 会变化，需要重新登记，否则守护进程会拒绝连接
    NSString *registered = [NSString stringWithContentsOfFile:CLIENT_REQUIREMENT_PATH encoding:NSUTF8StringEncoding error:nil];
    if (![registered isEqualToString:LMRequirementOfSelf()]) {
        NSLog(@"%s code identity changed", __FUNCTION__);
        return YES;
    }
    // 从 dmg 手动拖进去的 App 归当前用户所有，守护进程不会信任它
    if (!LMBundleIsLockedByRoot(DEFAULT_APP_PATH)) {
        NSLog(@"%s installed app is not owned by root", __FUNCTION__);
        return YES;
    }
    return NO;
}

// 开始安装（一次授权完成 copySelf + install，只弹一次密码框）
+ (int)startToInstall
{
    // 提权前确认磁盘上的 App 就是当前正在运行的这一份，且没有被改动
    NSString *requirement = LMRequirementOfSelf();
    NSString *appPath = [[NSBundle mainBundle] bundlePath];
    if (requirement == nil || !LMBundleSatisfiesRequirement(appPath, requirement)) {
        NSLog(@"%s [security] abort, app bundle has been modified: %@", __FUNCTION__, appPath);
        return QMINST_ERR_SIGNATURE;
    }

    // Step 1: 以 root 把自身复制到 /Applications
    NSString *agentPath = [[[NSBundle mainBundle] privateFrameworksPath] stringByAppendingPathComponent:DAEMON_APP_NAME];
    STPrivilegedTask *copyTask = [STPrivilegedTask launchedPrivilegedTaskWithLaunchPath:agentPath
                                                                              arguments:@[@kCopySelfToApplication]];
    [copyTask waitUntilExit];
    int copyRet = [copyTask terminationStatus];
    NSLog(@"%s copySelfToApplication: %d", __FUNCTION__, copyRet);
    if (copyRet == STPrivilegedAuthorizationError) {
        return STPrivilegedAuthorizationError;
    }

    // 再次提权前确认复制过去的就是当前这份 App
    if (!LMBundleSatisfiesRequirement(DEFAULT_APP_PATH, requirement)) {
        NSLog(@"%s [security] abort, installed app is not the running one: %@", __FUNCTION__, DEFAULT_APP_PATH);
        return QMINST_ERR_SIGNATURE;
    }

    // Step 2: 安装守护进程（复用同一授权，不会再弹密码框）
    NSString *installAgentPath = [[[NSBundle bundleWithPath:DEFAULT_APP_PATH] privateFrameworksPath] stringByAppendingPathComponent:DAEMON_APP_NAME];
    NSArray *arguments = @[@kInstallCmd_cstr,
                           NSUserName(),
                           [LMVersionHelper fullVersionFromBundle:[NSBundle mainBundle]],
                           [NSString stringWithFormat:@"%d", getpid()]];
    STPrivilegedTask *installTask = [[STPrivilegedTask alloc] initWithLaunchPath:installAgentPath arguments:arguments];
    OSStatus status = [installTask launch];
    if (status != errAuthorizationSuccess) {
        NSLog(@"%s install launch failed: %d", __FUNCTION__, (int)status);
        return -1;
    }
    [installTask waitUntilExit];
    int installRet = [installTask terminationStatus];
    NSLog(@"%s install: %d", __FUNCTION__, installRet);
    return installRet;
}

@end
