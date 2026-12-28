//
//  LMCodeIdentity.h
//  Lemon / LemonDaemon 共用
//
//  不依赖开发者证书的代码身份校验。
//  以代码自身的 designated requirement 作为身份：ad-hoc 签名时它就是 cdhash，
//  因此只有「安装时的那一份 App」才能通过校验，重新编译后需要重新安装。
//

#import <Foundation/Foundation.h>
#import <bsm/libbsm.h>

NS_ASSUME_NONNULL_BEGIN

/// 安装时由 root 写入，记录允许连接守护进程的 App 身份（所在目录仅 root 可写）
#define CLIENT_REQUIREMENT_PATH @"/Library/Application Support/Lemon/client.requirement"

/// 严格校验 bundle 完整性（含嵌套代码），通过后返回它的 designated requirement；校验失败返回 nil
NSString * _Nullable LMRequirementOfBundle(NSString *bundlePath);

/// 严格校验 bundle 完整性，并要求满足 requirement
BOOL LMBundleSatisfiesRequirement(NSString *bundlePath, NSString *requirement);

/// 当前进程的 designated requirement
NSString * _Nullable LMRequirementOfSelf(void);

/// bundle 内所有文件都归 root 所有且其他用户不可写
BOOL LMBundleIsLockedByRoot(NSString *bundlePath);

/// audit token 对应的运行中进程满足 requirement，且它的 bundle（含资源）完整、只有 root 能改动。
/// 系统只保证运行中的代码未被改动，nib 等资源要在这里校验
BOOL LMProcessSatisfiesRequirement(audit_token_t token, NSString *requirement);

NS_ASSUME_NONNULL_END
