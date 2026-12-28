//
//  LMDaemonListenerDelegate.m
//  LemonDaemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMDaemonListenerDelegate.h"
#import "LMDaemonXPCProtocol.h"
#import "LMDaemonXPCService.h"
#import "LMCodeIdentity.h"

@interface NSXPCConnection (LMAuditToken)
// 系统已有实现，但未在公开头文件中声明
@property (nonatomic, readonly) audit_token_t auditToken;
@end

@implementation LMDaemonListenerDelegate

- (BOOL)listener:(NSXPCListener *)listener shouldAcceptNewConnection:(NSXPCConnection *)newConnection {
    // 守护进程以 root 运行，只接受安装时登记的那个 App；读不到登记信息时一律拒绝
    NSString *requirement = [NSString stringWithContentsOfFile:CLIENT_REQUIREMENT_PATH encoding:NSUTF8StringEncoding error:nil];
    if (requirement.length == 0 || !LMProcessSatisfiesRequirement(newConnection.auditToken, requirement)) {
        NSLog(@"[security] reject connection from pid %d", newConnection.processIdentifier);
        return NO;
    }

    newConnection.exportedInterface = [NSXPCInterface interfaceWithProtocol:@protocol(LMDaemonXPCProtocol)];
    newConnection.exportedObject = [LMDaemonXPCService new];
    [newConnection resume];
    return YES;
}

@end
