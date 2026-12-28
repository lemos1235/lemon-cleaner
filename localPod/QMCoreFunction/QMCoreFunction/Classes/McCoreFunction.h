//
//  McCoreFunction.h
//  McCoreFunction
//
//
//  Copyright (c) 2012 Magican Software Ltd. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "McCoreFunctionCommon.h"
#import "QMFullDiskAccessManager.h"

typedef enum: NSUInteger {
    AppBinaryType_None = 0,
    AppBinaryType_X86,
    AppBinaryType_Arm64,
    AppBinaryType_Both,
} AppBinaryType;

@class McFunCleanFile;

/// 需要 root 权限的操作，经 XPC 交给守护进程执行
@interface McCoreFunction : NSObject
{
    McFunCleanFile * funCleanFile;
}

+ (id)shareCoreFuction;

/// 裁剪二进制中多余的架构
- (void)cutunlessBinary:(NSString *)path
                  array:(NSArray *)pathArray
             removeType:(AppBinaryType)type;

/// 通过 pid + keyword 杀进程,防止误杀(因为上层调用和Daemon 真正执行有时间窗口).
/// keyword 不能为空,key 可以为:进程名或者进程路径.
- (void)killProcessByID:(int)pid ifMatch:(NSString *)keyword;

- (NSDictionary*)getFileInfo:(NSString *)filePath;

/// remove files
- (BOOL)cleanItemAtPath:(NSString *)path
                  array:(NSArray *)pathArray
             removeType:(McCleanRemoveType)type;

@end
