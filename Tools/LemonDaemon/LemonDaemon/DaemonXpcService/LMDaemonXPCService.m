//
//  LMDaemonXPCService.m
//  LemonDaemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMDaemonXPCService.h"
#import "LMXPCFunction.h"

@implementation LMDaemonXPCService

//build
- (void)buildXPCConnectChannel {
}

// reply with on data, just return value
- (void)sendDataToDaemon:(NSData *)paramData withReply:(void (^)(NSData *))replyData {
    // 客户端用一个短的 "ping" 探测守护进程是否就绪，它不是命令，与非法数据一样只回空应答
    if (![LMXPCFunction isValidCommand:paramData]) {
        replyData([NSData data]);
        return;
    }
    mc_pipe_cmd *pcmd = (mc_pipe_cmd *)[paramData bytes];
    mc_pipe_result *presult = NULL;
    [LMXPCFunction cmdDispather:pcmd result:&presult];
    if (presult == NULL) {
        NSLog(@"%s %d result is NULL", __FUNCTION__, pcmd->cmd_magic);
        replyData([NSData data]);
        return;
    }
    NSData *data = [NSData dataWithBytes:presult length:presult->size];
    free(presult);
    replyData(data);
}

@end
