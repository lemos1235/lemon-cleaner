//
//  LMXPCFunction.h
//  LemonDaemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "McPipeStruct.h"

@interface LMXPCFunction : NSObject

/// 校验命令的声明长度、参数结构体和其中的字符串都没有超出数据边界，未知命令返回 NO
+ (BOOL)isValidCommand:(NSData *)data;

+ (mc_pipe_result *)cmdSimpleReply:(int)ret magic:(int)magic;
+ (void)cmdDispather:(mc_pipe_cmd *)pcmd result:(mc_pipe_result **)ppresult;

@end
