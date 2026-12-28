//
//  PreLaunch.h
//  Lemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface PreLaunch : NSObject

/// 关键文件缺失、版本号不同，或守护进程登记的不是当前这份 App 时需要安装
+ (BOOL)needToInstall;

/// 提权安装。返回 0 表示成功，STPrivilegedAuthorizationError 表示用户取消授权
+ (int)startToInstall;

@end
