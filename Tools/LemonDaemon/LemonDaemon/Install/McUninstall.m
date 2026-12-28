//
//  McUninstall.m
//  McDaemon
//
//  Copyright 2011 Magican Software Ltd. All rights reserved.
//

#import "McUninstall.h"
#import "CmcProcess.h"
#import "CmcFileAction.h"
#import "McPipeStruct.h"
#import "LMDMVersionHelper.h"
#import <pwd.h>
#import <sys/stat.h>
#import <sys/xattr.h>
#import <errno.h>
#import <Security/Security.h>
#import "LMPlistHelper.h"
#import "ExecuteCmdHelper.h"
#import "LMCodeIdentity.h"

// 判断当前系统版本是否在指定版本数组中的公共方法
BOOL isCurrentSystemVersionInArray(NSArray<NSString *> *versionArray) {
    if (versionArray.count == 0) {
        return NO;
    }
    
    NSOperatingSystemVersion systemVersion = [[NSProcessInfo processInfo] operatingSystemVersion];
    NSString *currentVersion = [NSString stringWithFormat:@"%ld.%ld.%ld",
                                    systemVersion.majorVersion,
                                    systemVersion.minorVersion,
                                    systemVersion.patchVersion];
    
    return [versionArray containsObject:currentVersion];
}

// 13.7.5 / 13.7.5 用户覆盖安装后守护进程拉不起来，发现控制 "com.tencent.Lemon.listen" 在该版本上失效，使用  "com.tencent.Lemon"
BOOL isRepairFailedSystemVersion(void) {
    return isCurrentSystemVersionInArray(@[@"13.7.5", @"13.7.6"]);
}

//如果Application里没有Lemon.app或version不一样，则执行copy操作。
int copyFileIfNeed() {
    NSLog(@"%s", __FUNCTION__);
    // 这里selfPath获取到的是daemon在app中的路径
    //daemon放在Lemon.app/Contents/Frameworks目录下。
    NSString *selfPath = [[NSBundle mainBundle] bundlePath];
    NSString *selfAppPath = [[selfPath stringByDeletingLastPathComponent] stringByDeletingLastPathComponent];
    NSFileManager *fm = [NSFileManager defaultManager];
    
    if ([selfAppPath isEqualToString:DEFAULT_APP_PATH]) {
        //现在return 0;
        NSLog(@"%s selfAppPath=%@, already in /Applications no need to copy", __FUNCTION__, selfAppPath);
        return 0;
    }
    BOOL isExistInApplication = [fm fileExistsAtPath:DEFAULT_APP_PATH];
    
    NSString *myVer = [LMDMVersionHelper fullVersionFromBundle:[NSBundle bundleWithPath:selfAppPath]];
    NSString *oldVer = [LMDMVersionHelper fullVersionFromBundle:[NSBundle bundleWithPath:DEFAULT_APP_PATH]];
    // 同一版本号重新编译后内容也会变化，因此版本号和代码签名都一致才算相同
    NSString *myRequirement = LMRequirementOfBundle(selfAppPath);
    if (myRequirement == nil) {
        NSLog(@"[security] %s abort, source app is damaged or modified: %@", __FUNCTION__, selfAppPath);
        return -1;
    }
    BOOL isSameAsInstalledVersion = oldVer != nil && [myVer isEqualToString:oldVer]
        && LMBundleSatisfiesRequirement(DEFAULT_APP_PATH, myRequirement);
    NSLog(@"%s, oldVer = %@, newVer = %@", __FUNCTION__, oldVer, myVer);
    NSLog(@"%s selfPath=%@, LemonInApplicationPath:%d", __FUNCTION__, selfAppPath, isExistInApplication);
    
    int ret = 0;
    if (!isExistInApplication || !isSameAsInstalledVersion) {
        NSLog(@"%s, need to move file", __FUNCTION__);
        // copy的时候先把卸载监控unload掉
        unloadPlistByLable(DAEMON_UNINSTALL_LAUNCHD_LABLE);
        // 上一次卸载的时候，在uninstall 例程里unload uninstall plist, 因为launch unload的时候会杀Daemon进程，
        // 但有时Daemon杀不死，系统会在当前用户下，注册一个uninstall plist agent，
        // 然后把Daemon下的uninstall plist remove掉。所以这里做一下清理工作。
        unloadAgentPlistByLableForAllUser(DAEMON_UNINSTALL_LAUNCHD_LABLE);
        if (fileMoveTo((char *)[selfAppPath UTF8String], (char *)[DEFAULT_APP_PATH UTF8String], MCCMD_MOVEFILE_COPY) == -1)
        {
            NSLog(@"%s Update fail when replacing APP file", __FUNCTION__);
            ret = -1;
        }
        loadPlist(DAEMON_UNINSTALL_LAUNCHD_PATH);
    } else {
        NSLog(@"%s, no need to move file", __FUNCTION__);
    }
    return ret;
}



uid_t getUidOfUser(NSString *userName) {
    struct passwd *pwd;
    pwd = getpwnam([userName UTF8String]);
    uid_t uid = pwd->pw_uid;
    NSLog(@"%s, userName:%@, uid:%d", __FUNCTION__, userName, uid);
    return uid;
}

void delFileOrDir(NSString *file) {
    NSFileManager *fileMgr = [NSFileManager defaultManager];
    NSError *error = nil;
    // remove deamon plist file
    if (![fileMgr removeItemAtPath:file error:&error]) {
        NSLog(@"removeAllFiles %@ error: %@", file, error);
    }else{
        NSLog(@"removeAllFiles %@ success: %@", file, error);
    }
}


void killProcessByExecname(NSArray<NSString *> * execNameArray) {
    NSLog(@"%s", __FUNCTION__);
    ProcessInfo_t *proc_info = NULL;
    int ret = CmcGetProcessInfo(McprocNone, 0, NO, &proc_info);
    NSProcessInfo *curProcessInfo = [NSProcessInfo processInfo];
    int curProcessId = [curProcessInfo processIdentifier];
    if (ret > 0)
    {
        NSString *exeName;
        for (int i = 0; i < ret; i++)
        {
            // 预防要杀其他Daemon进程的时候，把自己杀了
            if (curProcessId == proc_info[i].pid) {
                continue;
            }
            exeName = [NSString stringWithUTF8String:proc_info[i].pExeName];
            //覆盖安装的时候也强杀下Monitor
            //            NSLog(@"%s, exeName:%@, path:%s, pid:%d", __FUNCTION__,exeName, proc_info[i].pExeName, proc_info[i].pid);
            if ([execNameArray containsObject:exeName]) {
                system([[NSString stringWithFormat:@"kill -9 %d", proc_info[i].pid] UTF8String]);
                NSLog(@"kill: '%@' Process ID:'%d'", exeName, proc_info[i].pid);
            }
        }
    }
    
    if (proc_info != NULL)
        free(proc_info);
}


// 根据应用名杀应用，但用户exceptUser下的应用不杀。
void killProcessByExecnameExceptUser(NSArray<NSString *> * execNameArray, const char *exceptUser) {
    NSLog(@"%s", __FUNCTION__);
    ProcessInfo_t *proc_info = NULL;
    int ret = CmcGetProcessInfo(McprocNone, 0, NO, &proc_info);
    NSProcessInfo *curProcessInfo = [NSProcessInfo processInfo];
    int curProcessId = [curProcessInfo processIdentifier];
    if (ret > 0)
    {
        NSString *exeName;
        for (int i = 0; i < ret; i++)
        {
            // 预防要杀其他Daemon进程的时候，把自己杀了
            if (curProcessId == proc_info[i].pid) {
                continue;
            }
            
            if (strcmp(proc_info[i].pUserName, exceptUser) == 0) {
                continue;
            }
            
            exeName = [NSString stringWithUTF8String:proc_info[i].pExeName];
            if ([execNameArray containsObject:exeName]) {
                system([[NSString stringWithFormat:@"kill -9 %d", proc_info[i].pid] UTF8String]);
                NSLog(@"kill: '%@' of user:%s Process ID:'%d'", exeName, proc_info[i].pUserName,  proc_info[i].pid);
            }
        }
    }
    
    if (proc_info != NULL)
        free(proc_info);
}


//卸载自身时做最后清理操作
// 移除文件和unload agent和daemon， 不删用户目录的data和pref, 不unload uninstall的plist (为了在卸载和覆盖安装时能复用代码）
void removeFilesExceptUserFileAndUninstallDaemon() {
    NSLog(@"%s", __FUNCTION__);
    //    unloadPlist(DAEMON_LAUNCHD_PATH);
    //    unloadPlist(TRASH_MONITOR_LAUNCHD_PATH);
    //    unloadAgentPlist(MONITOR_LAUNCHD_PATH);
    //没有plist也能unload
    
    NSArray<NSNumber *> * uidArray = getCurrentLogInUserId();
    NSLog(@"curr login user:%@", uidArray);
    for (NSNumber *uid in uidArray) {
        NSLog(@"kill agent for %@", uid);
        unloadAgentPlistByLabel(MONITOR_LAUNCHD_LABLE, [uid intValue]);
        unloadAgentPlistByLabel(TRASH_MONITOR_LAUNCHD_LABLE, [uid intValue]);
        // 上一次卸载的时候，在uninstall 例程里unload uninstall plist, 因为launch unload的时候会杀Daemon进程，
        // 但有时Daemon杀不死，系统会在当前用户下，注册一个uninstall plist agent，
        // 然后把Daemon下的uninstall plist remove掉。所以这里做一下清理工作。
        unloadAgentPlistByLabel(DAEMON_UNINSTALL_LAUNCHD_LABLE, [uid intValue]);
    }
    
    unloadPlistByLable(DAEMON_LAUNCHD_LABLE);
    unloadPlistByLable(OLD_DAEMON_LAUNCHD_LABLE);
    unloadPlistByLable(DAEMON_STARTUP_LISTEN_LABLE);

    // remove deamon plist file
    delFileOrDir(DAEMON_LAUNCHD_PATH);
    
    delFileOrDir(MONITOR_LAUNCHD_PATH);
    delFileOrDir(DAEMON_STARTUP_LISTEN_LAUNCHD_PATH);
    
    //这里是为了兼容旧版本的1.06版本，1.06版本卸载残留检测注册的是Daemon, plist放在/Library/LaunchDaemons/com.tencent.Lemon.trash.plist里
    //1.07版移到了~/Library/LaunchAgents/com.tencent.Lemon.trash.plist中，并且注册成了Agent.
    unloadPlistByLable(TRASH_MONITOR_LAUNCHD_LABLE);
    
    //删除用户目录下的~/Library/LaunchAgents/com.tencent.Lemon.trash.plist
    NSFileManager *fileMgr = [NSFileManager defaultManager];
    NSArray *userNameArray = [fileMgr contentsOfDirectoryAtPath:@"/Users/" error:nil];
    for (NSString *userName in userNameArray)
    {
        if ([userName isEqualToString:@"Shared"] || [userName hasPrefix:@"."])
            continue;
        
        NSString *homePath = [NSString stringWithFormat:@"/Users/%@", userName];
        
        // 删除配置文件
        NSString *plistPath = [homePath stringByAppendingPathComponent:TRASH_MONITOR_LAUNCHD_PATH];
        delFileOrDir(plistPath);
    }
    
    // 删除support 目录
    delFileOrDir(APP_SUPPORT_PATH);
    delFileOrDir(APP_SUPPORT_PATH2);
    //删除旧版本的Monitor
//    delFileOrDir(MONITOR_APP_PATH);
    delFileOrDir(OLD_MONITOR_APP_PATH);
    delFileOrDir(OLD_MONITOR_APP_PATH_2);

}



// 复制出来的 App 仍归源文件的用户所有，任何同用户进程都能改动其中的资源。
// 改为 root 所有，并去掉 ACL 和组/其他用户的写权限
static BOOL lockAppBundle(NSString *appPath)
{
    executeLaunchPath(@"/usr/sbin/chown", @[@"-hR", @"root:wheel", appPath]);
    executeLaunchPath(@"/bin/chmod", @[@"-RN", appPath]);
    executeLaunchPath(@"/bin/chmod", @[@"-R", @"go-w", appPath]);
    return LMBundleIsLockedByRoot(appPath);
}

int intsallSub(const char *szUserName, const char *szVersion, int nUserPid)
{
    NSLog(@"%s", __FUNCTION__);
    
    
    // 确认自身是在Applications目录下运行
    NSString *selfPath = [[NSBundle mainBundle] executablePath];
    NSString *selfFolder = [selfPath stringByDeletingLastPathComponent];
    if (![selfFolder hasPrefix:DEFAULT_APP_PATH])
    {
        return QMINST_ERR_POSITION;
    }
    
    
    NSFileManager *fileMgr = [NSFileManager defaultManager];
    
    // 检查用户名是否真实
    //    NSString *userHomePath = [NSString stringWithFormat:@"/Users/%s", szUserName];
    //    if (![fileMgr fileExistsAtPath:userHomePath])
    //    {
    //        return;
    //    }
    
    // 创建support目录
    NSString *supportPath = APP_SUPPORT_PATH;
    if (![fileMgr createDirectoryAtPath:supportPath withIntermediateDirectories:YES attributes:nil error:nil])
    {
        return QMINST_ERR_CREATESUPPORT;
    }
    
    //文件权限及所有者
    NSDictionary *modeAttr = @{NSFilePosixPermissions:@(0777)};//[NSDictionary dictionaryWithObject:[NSNumber numberWithShort:0777] forKey:NSFilePosixPermissions];
    NSDictionary *rootAttr = @{NSFileOwnerAccountName:@"root",NSFileGroupOwnerAccountName:@"admin"};
    
    // 创建用户可读写的Data目录
    NSString *dataPath = [supportPath stringByAppendingPathComponent:APP_DATA_NAME];
    if (![fileMgr createDirectoryAtPath:dataPath withIntermediateDirectories:YES attributes:modeAttr error:nil])
    {
        return QMINST_ERR_CREATEDATA;
    }
    
    // 将自身拷贝过去
    NSString *agentPath = [supportPath stringByAppendingPathComponent:[selfPath lastPathComponent]];
    [fileMgr removeItemAtPath:agentPath error:nil];
    if (![fileMgr copyItemAtPath:selfPath toPath:agentPath error:nil])
    {
        return QMINST_ERR_COPYSELF;
    }
    [fileMgr setAttributes:rootAttr ofItemAtPath:agentPath error:nil];
    // [macOS 27 适配] 清理 daemon 二进制的 quarantine 属性
    removexattr([agentPath fileSystemRepresentation], "com.apple.quarantine", 0);
    
    // 检查目录并创建
    NSString *daemonFolder = [DAEMON_LAUNCHD_PATH stringByDeletingLastPathComponent];
    if (![fileMgr fileExistsAtPath:daemonFolder])
        [fileMgr createDirectoryAtPath:daemonFolder withIntermediateDirectories:NO attributes:nil error:nil];
    
    // 先锁定再校验签名，避免校验之后内容又被改动
    if (!lockAppBundle(DEFAULT_APP_PATH))
    {
        NSLog(@"[security] %s failed to lock %@", __FUNCTION__, DEFAULT_APP_PATH);
        return QMINST_ERR_OWNERSHIP;
    }
    
    // 登记允许连接守护进程的 App，必须早于守护进程启动
    NSString *requirement = LMRequirementOfBundle(DEFAULT_APP_PATH);
    if (![requirement writeToFile:CLIENT_REQUIREMENT_PATH atomically:YES encoding:NSUTF8StringEncoding error:nil])
    {
        return QMINST_ERR_SIGNATURE;
    }
    [fileMgr setAttributes:@{NSFileOwnerAccountName:@"root", NSFileGroupOwnerAccountName:@"wheel", NSFilePosixPermissions:@(0644)}
              ofItemAtPath:CLIENT_REQUIREMENT_PATH error:nil];
    
    // 拷贝launchd配置文件
    NSString *resourcesPath = [DEFAULT_APP_PATH stringByAppendingPathComponent:@"Contents/Resources"];
    NSString *agentLaunchdSrcPath = [resourcesPath stringByAppendingPathComponent:[DAEMON_LAUNCHD_PATH lastPathComponent]];
    [fileMgr removeItemAtPath:DAEMON_LAUNCHD_PATH error:nil];
    if (![fileMgr copyItemAtPath:agentLaunchdSrcPath toPath:DAEMON_LAUNCHD_PATH error:nil])
    {
        return QMINST_ERR_COPYPLIST;
    }
    [fileMgr setAttributes:rootAttr ofItemAtPath:DAEMON_LAUNCHD_PATH error:nil];
    // [macOS 27 适配] 清理 quarantine 属性，否则 launchd 拒绝加载
    removexattr([DAEMON_LAUNCHD_PATH fileSystemRepresentation], "com.apple.quarantine", 0);
    // 无条件 load daemon plist，确保安装后 daemon 立即以 root 启动
    {
        int result = loadPlist(DAEMON_LAUNCHD_PATH);
        NSLog(@"%s, load daemon plist result: %d", __FUNCTION__, result);
    }
    
    //    NSString *loadCmd = [NSString stringWithFormat:@"launchctl load -w %@", DAEMON_LAUNCHD_PATH];
    //    system([loadCmd UTF8String]);
    
    // Security fix: listen plist 拷贝逻辑已移除
    
    // 拷贝自身uninstall launchd配置文件
    NSString *uninsatllLaunchSrcPath = [resourcesPath stringByAppendingPathComponent:[DAEMON_UNINSTALL_LAUNCHD_PATH lastPathComponent]];
    [fileMgr removeItemAtPath:DAEMON_UNINSTALL_LAUNCHD_PATH error:nil];
    if (![fileMgr copyItemAtPath:uninsatllLaunchSrcPath toPath:DAEMON_UNINSTALL_LAUNCHD_PATH error:nil]) {
        return QMINST_ERR_COPYPLIST;
    }
    [fileMgr setAttributes:rootAttr ofItemAtPath:DAEMON_UNINSTALL_LAUNCHD_PATH error:nil];
    // [macOS 27 适配] 清理 quarantine 属性
    removexattr([DAEMON_UNINSTALL_LAUNCHD_PATH fileSystemRepresentation], "com.apple.quarantine", 0);
    loadPlist(DAEMON_UNINSTALL_LAUNCHD_PATH);
    
    
    // 写入版本文件
    NSString *versionPath = [supportPath stringByAppendingPathComponent:INST_VERSION_NAME];
    NSString *versionStr = [NSString stringWithUTF8String:szVersion];
    [versionStr writeToFile:versionPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    NSLog(@"%s, write %@ to versionfile", __FUNCTION__, versionStr);
    
    NSLog(@"Install finished PID: %d", getpid());
    return QMINST_ERR_OK;
}

int InstallCastle(const char *szUserName, const char *szVersion, int nUserPid)
{
    
    NSLog(@"%s, userName:%s", __FUNCTION__, szUserName);
    // 确认自身是root权限
    if (getuid() != 0 && geteuid() != 0)
    {
        return QMINST_ERR_PRIVILEGE;
    }
    
    // 自身设置为root，以免调用子程序时默认使用用户权限
    if (setuid(0) != 0)
    {
        return QMINST_ERR_PRIVILEGE;
    }
    
    // 杀其他登陆用户的Tencent Lemon.app 和update.app, 不杀当前登陆用户的Tencent Lemon和update.app， 因为安装流程可能是从update和双击Lemon触发，所以不能杀。
    //NSArray *lemonToKill = @[[MAIN_APP_NAME stringByDeletingPathExtension], [UPDATE_APP_NAME stringByDeletingPathExtension]];
    NSArray *lemonToKill = @[[MAIN_APP_NAME stringByDeletingPathExtension]]; //老代码(1.06及以下）传过来的userName有问题，暂时屏蔽杀update
    killProcessByExecnameExceptUser(lemonToKill, szUserName);
    
    // 清理旧的残留，不删除preference
    removeFilesExceptUserFileAndUninstallDaemon();
    
    //unload 卸载plist， 这里不放在removeFilesExceptUserFileAndUninstallDaemon的原因是
    //为了使removeFilesExceptUserFileAndUninstallDaemon的代码可以在卸载的时候复用。
    //卸载的时候removeFilesExceptUserFileAndUninstallDaemon里不能unload卸载的plist，因为unload卸载plist的时候同时会把
    //卸载程序杀掉。
    unloadPlistByLable(DAEMON_UNINSTALL_LAUNCHD_LABLE);
    delFileOrDir(DAEMON_UNINSTALL_LAUNCHD_PATH);
    
    // 杀进程
    NSArray * exeNamesToKill = @[DAEMON_APP_NAME, [MONITOR_APP_NAME stringByDeletingPathExtension], [OLD_MONITOR_APP_NAME stringByDeletingPathExtension]];
    //    NSArray * exeNamesToKill = @[[MONITOR_APP_NAME stringByDeletingPathExtension]];
    killProcessByExecname(exeNamesToKill);
    
    // 13.7.5 / 13.7.6 安装新包卸载守护进程
    if (isRepairFailedSystemVersion()) {    // 13.7.5卸载listen无效
        delFileOrDir(DAEMON_STARTUP_LISTEN_SOCKT);  // 需要清理掉socket文件，否则还是无效
        int result = unloadPlistByLable(OLD_DAEMON_LAUNCHD_LABLE);
        NSLog(@" [repair] %s, unload deamon : %d", __FUNCTION__, result);
    }
    
    //    //真实安装
    return intsallSub(szUserName, szVersion, nUserPid);
}

void uninstallCastle() {
    NSLog(@"%s", __FUNCTION__);
    NSString *agentPath =  [APP_SUPPORT_PATH stringByAppendingPathComponent:DAEMON_APP_NAME];
    NSArray *arguments = [NSArray arrayWithObjects:[NSString stringWithUTF8String:kUninstallCmd_cstr], nil];
    // 启动卸载
    [NSTask launchedTaskWithLaunchPath:agentPath arguments:arguments];
}

void uninstallSub() {
    NSLog(@"%s, uid:%d", __FUNCTION__, getuid());
    // 杀Lemon.app和update.app
    // 确认自身是root权限
    if (getuid() != 0 && geteuid() != 0)
    {
        NSLog(@"%s, error not running in root", __FUNCTION__);
        return;
    }
    
    // 自身设置为root，以免调用子程序时默认使用用户权限
    if (setuid(0) != 0)
    {
        NSLog(@"%s, setuid(0) error", __FUNCTION__);
        return;
    }
    
    NSArray *lemonToKill = @[[MAIN_APP_NAME stringByDeletingPathExtension]];
    killProcessByExecname(lemonToKill);
    
    // 清理旧的残留, unload Plist
    removeFilesExceptUserFileAndUninstallDaemon();
    
    //removeOld File
    //MARK:TODO
    //枚举所有的用户目录  (删除所有用户目录下的相关文件->好像没有必要性哈.安装的时候不会在所有用户的目录下生成这些文件.)
    NSFileManager *fileMgr = [NSFileManager defaultManager];
    NSArray *userNameArray = [fileMgr contentsOfDirectoryAtPath:@"/Users/" error:nil];
    for (NSString *userName in userNameArray)
    {
        if ([userName isEqualToString:@"Shared"] || [userName hasPrefix:@"."])
            continue;
        
        NSString *homePath = [NSString stringWithFormat:@"/Users/%@", userName];
        NSLog(@"uninstallSub uninsall user home directory is %@", homePath);
        
        // 删除配置文件
        NSString *mainSetFile = [homePath stringByAppendingPathComponent:APP_PLIST_PATH];
        delFileOrDir(mainSetFile);
        NSString *monitorSetFile = [homePath stringByAppendingPathComponent:MONITOR_PLIST_PATH];
        delFileOrDir(monitorSetFile);
        
        // 删除用户下的support目录下的文件
        NSString *supportFolder = [homePath stringByAppendingPathComponent:APP_SUPPORT_PATH];
        delFileOrDir(supportFolder);
        
        // 删除用户下的support目录下的文件
        NSString *supportFolder2 = [homePath stringByAppendingPathComponent:APP_SUPPORT_PATH2];
        delFileOrDir(supportFolder2);
        
        // 删除用户下的support目录下的文件(monitor)
        NSString *monitorSupportFolder = [homePath stringByAppendingPathComponent:APP_SUPPORT_PATH_MONITOR];
        delFileOrDir(monitorSupportFolder);
        
        // 删除用户下的support目录下的文件(lemon menu bar)
        NSString *menuBarSupportFolder = [homePath stringByAppendingPathComponent:APP_SUPPORT_PATH_OLD_MONITOR];
        delFileOrDir(menuBarSupportFolder);
    }
    
    NSArray * exeNamesToKill = @[DAEMON_APP_NAME, [MONITOR_APP_NAME stringByDeletingPathExtension], [OLD_MONITOR_APP_NAME stringByDeletingPathExtension]];
    killProcessByExecname(exeNamesToKill);
    
    
    delFileOrDir(DAEMON_UNINSTALL_LAUNCHD_PATH);
    unloadPlistByLable(DAEMON_UNINSTALL_LAUNCHD_LABLE);
    //不要在这里之后插入清理代码，unloadPlistByLable(DAEMON_UNINSTALL_LAUNCHD_LABLE)的时候会把进程杀掉，后面的代码可能执行不了
    NSLog(@"%s end", __FUNCTION__);
    exit(0);
}
