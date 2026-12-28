//
//  McCoreFunction.m
//  McCoreFunction
//
//  
//  Copyright (c) 2012 Magican Software Ltd. All rights reserved.
//

#import "McCoreFunction.h"
#import "McFunCleanFile.h"
#import "McPipeStruct.h"
#import "LMXpcClient.h"
#import "NSString+Extension.h"

@implementation McCoreFunction

+ (void)initialize
{
    //    init_pipes();
    init_xpc();
}

- (id)init
{
    self = [super init];
    if (self)
    {
        funCleanFile = [[McFunCleanFile alloc] init];
    }
    
    return self;
}


+ (id)shareCoreFuction
{
    static dispatch_once_t onceToken = 0;
    __strong static id instance = nil;
    dispatch_once(&onceToken, ^{
        instance = [[self alloc] init];
    });
    
    return instance;
}


- (void)killProcessByID:(int)pid ifMatch:(NSString *)keyword
{
    _dm_kill_process_with_keyword(pid, [keyword UTF8String]);
}
/*
 内部逻辑复杂, 暂不修改为同步+ 异步接口
 删除文件/移动到回收站，并删除无用的二进制
 removePaths:需要删除的路径
 cutBinPaths:需要删除无用的二进制的路径
 cleanDelegate:删除文件委托
 type:删除文件方式（删除/移动到回收站/采用高权限）
 */

- (BOOL)cleanItemAtPath:(NSString *)path
                  array:(NSArray *)pathArray
             removeType:(McCleanRemoveType)type;
{
#ifdef DEBUG
    if (path)
        NSLog(@"path : %@", path);
    if (pathArray)
        NSLog(@"pathArray : %@", pathArray);
    return YES;
#else
    if (path && pathArray)  //互斥, 防止2个都有值, 而不是防止2个都为空
        return NO;
    if (path)
        NSLog(@"path : %@ ", path);
    if (pathArray)
        NSLog(@"pathArray : %@", pathArray);
    return [self->funCleanFile cleanItemAtPath:path array:pathArray delegate:nil removeType:type];
#endif
}

- (void)cutunlessBinary:(NSString *)path
                 array:(NSArray *)pathArray
            removeType:(AppBinaryType)type {
    [self->funCleanFile cutunlessBinary:pathArray removeType:type];
    
}

// 暂未有调用, 不修改成 同步/ 异步方法.
// 暂未有调用, 不修改成 同步/ 异步方法.
static void pack_smc_event(NSMutableArray *fsData, double *fs_data, int ret) {
    if (ret > 0)
    {
        for (int i = 0; i < ret; i++)
        {
            [fsData addObject:[NSNumber numberWithDouble:fs_data[i]]];
        }
    }
}


// 更新程序
static void getVersionByPath(NSString **fullVersion, NSString *newAppPath) {
    NSBundle *newBundle = [NSBundle bundleWithPath:newAppPath];
    NSString *curVersion = [[newBundle infoDictionary] objectForKey:@"CFBundleShortVersionString"];
    NSString *buildVersion = [[newBundle infoDictionary] objectForKey:@"CFBundleVersion"];
    *fullVersion = [curVersion stringByAppendingPathComponent:buildVersion];
}


// 摄像头或音频接口

// changeNetworkInfo is chmod 644 /dev/bpf* for get network info
// purgeMemory
// unInstallPlist  只是执行了 launchctl unload 操作,没有移除 plist 文件
- (NSDictionary*)getFileInfo:(NSString *)filePath{
    get_file_info *file_info = NULL;
    int fun_ret = _getFileInfo([filePath UTF8String], &file_info);
    if (fun_ret <= 0 || (file_info == NULL))
    {
        return nil;
    }
    NSDictionary *resDic = @{@"fileSize": @(file_info->file_size)};
    free(file_info);
    return resDic;
}
//unload Kext 并且移除 kext文件
// pkgutil --forget
//pf is control the ipfw(or iptable)
// stat port using info(through lsof)

@end
