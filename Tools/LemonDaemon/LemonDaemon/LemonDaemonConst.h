//
//  LemonDaemonConst.h
//  LemonDaemon
//

//  Copyright © 2018 Tencent. All rights reserved.
//

#ifndef LemonDaemon_QMAgentConst_h
#define LemonDaemon_QMAgentConst_h

#define kInstallFinishNotify    @"InstallFinishNotify"

//Agent启动的任务
#define kLoadCmd_cstr           "loadBySystem"
#define kInstallCmd_cstr        "InstallLemon"
#define kUninstallCmd_cstr      "UninstallLemon"
#define kCopySelfToApplication  "copySelfToApplication"

//APP的BundleID
#define MAIN_APP_BUNDLEID       @"com.tencent.Lemon"
#define MONITOR_APP_BUNDLEID    @"com.tencent.LemonMonitor"
#define DAEMON_APP_BUNDLEID     @"com.tencent.LemonDaemon"

//APP的文件名
#define MAIN_APP_NAME           @"Tencent Lemon.app"
#define MONITOR_APP_NAME        @"LemonMonitor.app"
#define OLD_MONITOR_APP_NAME    @"Lemon Menu bar.app"
#define DAEMON_APP_NAME         @"LemonDaemon"

//路径相关
//#define DEFAULT_APP_PATH        @"/Users/torsysmeng/Library/Developer/Xcode/DerivedData/Lemon-gmfqyfrusrvxopduwpphgyjaxeqx/Build/Products/Release/Lemon.app"
#define DEFAULT_APP_PATH        @"/Applications/Tencent Lemon.app"
#define OLD_MONITOR_APP_PATH    @"/Library/Application Support/Lemon/LemonMonitor.app"
#define OLD_MONITOR_APP_PATH_2        @"/Applications/Utilities/Lemon Menu bar.app"
///Library/Application Support/Lemon/LemonMonitor.app

// DEPRECATED - socket 唤醒机制已移除
// #define DAEMON_ACTIVATOR_CMD   @"/Applications/Tencent\\ Lemon.app/Contents/Frameworks/LemonDaemonActivator"

//使用相对路径，因为该宏会在多个程序中使用，比如主的Lemon.app和LemonMonitor.app中就会有不同的值，所以要使用相对路径，就需要在各自的工程中另外定义
//#define MONITOR_APP_PATH        [[[NSBundle mainBundle] resourcePath] stringByAppendingPathComponent:MONITOR_APP_NAME]

#define APP_SUPPORT_PATH                        @"/Library/Application Support/Lemon"
#define APP_SUPPORT_PATH2                       @"/Library/Application Support/com.tencent.Lemon"
#define APP_SUPPORT_PATH_MONITOR                @"/Library/Application Support/com.tencent.LemonMonitor"
#define APP_SUPPORT_PATH_OLD_MONITOR            @"/Library/Application Support/com.tencent.Lemon-Menu-Bar"
#define DAEMON_LAUNCHD_PATH                     @"/Library/LaunchDaemons/com.tencent.Lemon.plist"
#define MONITOR_LAUNCHD_PATH                    @"/Library/LaunchAgents/com.tencent.LemonMonitor.plist"
#define TRASH_MONITOR_LAUNCHD_PATH              @"/Library/LaunchAgents/com.tencent.Lemon.trash.plist"
#define DAEMON_STARTUP_LISTEN_LAUNCHD_PATH      @"/Library/LaunchDaemons/com.tencent.Lemon.listen.plist"
#define DAEMON_UNINSTALL_LAUNCHD_PATH           @"/Library/LaunchDaemons/com.tencent.Lemon.uninstall.plist"

#define DAEMON_LAUNCHD_LABLE            @"com.tencent.LemonDaemon"
#define OLD_DAEMON_LAUNCHD_LABLE        @"com.tencent.Lemon"
#define MONITOR_LAUNCHD_LABLE           @"com.tencent.LemonMonitor"
#define TRASH_MONITOR_LAUNCHD_LABLE     @"com.tencent.Lemon.trash"
#define DAEMON_STARTUP_LISTEN_LABLE     @"com.tencent.Lemon.listen"
#define DAEMON_UNINSTALL_LAUNCHD_LABLE  @"com.tencent.Lemon.uninstall"

#define DAEMON_STARTUP_LISTEN_SOCKT     @"/var/run/com.tencent.Lemon.socket"

//配置文件
#define APP_PLIST_PATH          @"/Library/Preferences/com.tencent.Lemon.plist"
#define MONITOR_PLIST_PATH      @"/Library/Preferences/com.tencent.LemonMonitor.plist"

//其它文件名字
#define INST_VERSION_NAME       @"Version.log"
#define APP_DATA_NAME           @"Data"

// 垃圾桶App增加消息

// InstallCastle 函数的返回值
// OK
#define QMINST_ERR_OK               0
// 安装程序不在Applications目录下被运行
#define QMINST_ERR_POSITION         1
// 安装程序不拥有root权限
#define QMINST_ERR_PRIVILEGE        2
// 创建support目录失败
#define QMINST_ERR_CREATESUPPORT    3
// 创建data目录失败
#define QMINST_ERR_CREATEDATA       4
// 拷贝后台自身失败
#define QMINST_ERR_COPYSELF         5
// 拷贝后台启动文件失败
#define QMINST_ERR_COPYPLIST        6
// 拷贝监控启动文件失败
#define QMINST_ERR_SIGNATURE        10
// 无法把 App 改为 root 所有
#define QMINST_ERR_OWNERSHIP        11


//设备监控
#define K_THEME_MODE_SETTED @"theme_mode_setted"  //保存偏好设置中设置的主题样式, value 为 int 型; 1：light; 2:dark; 0:随系统变化

#define V_LIGHT_MODE    1       //light mode
#define V_DARK_MODE     2       //dark mode
#define V_FOLLOW_SYSTEM 0       //随系统变化

//卸载残留
#endif

