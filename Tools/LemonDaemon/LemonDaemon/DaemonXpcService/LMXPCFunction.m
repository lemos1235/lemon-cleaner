//
//  LMXPCFunction.m
//  LemonDaemon
//

//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMXPCFunction.h"
#import "CmcFileAction.h"
#import "ExecuteCmdHelper.h"
#import <Libproc.h>

@implementation LMXPCFunction


int kill_proc_if_match_keyword(mc_pipe_cmd *pcmd, mc_pipe_result **ppresult);

+ (BOOL)isValidCommand:(NSData *)data {
    if (data.length < sizeof(mc_pipe_cmd)) {
        return NO;
    }
    const mc_pipe_cmd *cmd = data.bytes;
    if (cmd->size < 0 || (NSUInteger)cmd->size != data.length) {
        return NO;
    }
    const void *param = cmd + 1;
    size_t paramSize = data.length - sizeof(mc_pipe_cmd);

    switch (cmd->cmd_magic) {
        case MCCMD_KILLPROC_WITH_KEY_WORD: {
            const op_simple_int_with_string *kill = param;
            return paramSize >= sizeof(*kill) && memchr(kill->str, 0, sizeof(kill->str)) != NULL;
        }
        case MCCMD_GET_FILE_INFO: {
            const op_file_path *file = param;
            return paramSize >= sizeof(*file) && memchr(file->szPath, 0, sizeof(file->szPath)) != NULL;
        }
        case MCCMD_FILEACTION: {
            const fileaction_param *action = param;
            if (paramSize < sizeof(*action) || action->count <= 0 || action->paths_size <= 0 ||
                (size_t)action->paths_size > paramSize - offsetof(fileaction_param, path_start)) {
                return NO;
            }
            // 每个字符串以 \0 结尾，处理时会按 count 逐个读取
            int terminators = 0;
            for (int i = 0; i < action->paths_size; i++) {
                terminators += action->path_start[i] == 0;
            }
            return terminators >= action->count;
        }
        default:
            return NO;
    }
}

// reply with on data, just return value
+ (mc_pipe_result *)cmdSimpleReply:(int)ret magic:(int)magic {
    int total_size = sizeof(mc_pipe_result);
    mc_pipe_result *presult = (mc_pipe_result *) malloc(total_size);
    presult->cmd_magic = magic;
    presult->size = total_size;
    presult->cmd_ret = ret;
    return presult;
}


+ (void)cmdDispather:(mc_pipe_cmd *)pcmd result:(mc_pipe_result **)ppresult {
#ifdef DEBUG
    NSLog(@"[info] cmdDispather");
#endif
    if (pcmd == NULL || ppresult == NULL)
        return;
    *ppresult = NULL;
    int total_size;
    int fun_ret;
    mc_pipe_result *presult;
    switch (pcmd->cmd_magic) {
        case MCCMD_KILLPROC_WITH_KEY_WORD:{
#ifdef DEBUG
            NSLog(@"[info] MCCMD_KILLPROC_WITH_KEY_WORD cmd");
#endif
            
            // kill process
            int fun_ret = kill_proc_if_match_keyword(pcmd, ppresult);
            *ppresult = [LMXPCFunction cmdSimpleReply:fun_ret magic:pcmd->cmd_magic];

            break;
        }
        case MCCMD_FILEACTION:{
#ifdef DEBUG
            NSLog(@"[info] MCCMD_FILEACTION cmd");
#endif

            fun_ret = -1;
            fileaction_param *file_param = (fileaction_param *) (pcmd + 1);

            // 注意: file_param->path_start 是一个 string 数组的起始位置. 每一个 string以 \0 分隔.
            switch (file_param->action) {
                case MC_FILE_DEL:
                    fun_ret = filesRemove(file_param->path_start, file_param->count);
                    break;

                case MC_FILE_BIN_CUT:
                    fun_ret = fileCutBinaries(file_param->path_start, file_param->count);
                    break;

                case MC_FILE_RECYCLE:
                    fun_ret = fileMoveToTrash(file_param->path_start, file_param->count);
                    break;

                case MC_FILE_TRUNCATE:
                    fun_ret = fileClearContent(file_param->path_start, file_param->count);
                    break;
                case MC_FILE_CUT:
                    fun_ret = fileCutContent(file_param->path_start, file_param->count,file_param->type);
                    break;
            }

            *ppresult = [self cmdSimpleReply:fun_ret magic:pcmd->cmd_magic];
            break;
        }
        case MCCMD_GET_FILE_INFO: {
#ifdef DEBUG
            NSLog(@"[info] MCCMD_GET_FILE_INFO cmd");
#endif

            op_file_path *plist_param = (op_file_path *) (pcmd + 1);
            NSString *path = [NSString stringWithUTF8String:plist_param->szPath];
            fun_ret = -1;

            //计算文件大小
            if ([[NSFileManager defaultManager] fileExistsAtPath:path]) {
                uint64 fileSize = 0;
                BOOL diskMode = YES;

                struct stat fileStat;
                if (lstat([path fileSystemRepresentation], &fileStat) == noErr) {
                    if (fileStat.st_mode & S_IFDIR)
                        fileSize = [self fastFolderSizeAtFSRef:path diskMode:diskMode];
                    else {
                        if (diskMode && fileStat.st_blocks != 0)
                            fileSize += fileStat.st_blocks * 512;
                        else
                            fileSize += fileStat.st_size;
                    }
                }
                total_size = sizeof(mc_pipe_result) + sizeof(get_file_info);
                presult = (mc_pipe_result *) malloc(total_size);
                get_file_info cmd_result;
                cmd_result.file_size = fileSize;

                // call functions
                presult->cmd_magic = pcmd->cmd_magic;
                presult->size = total_size;
                presult->cmd_ret = 1;

                memcpy(presult + 1, &cmd_result, sizeof(get_file_info));

                *ppresult = presult;
            } else {
                *ppresult = [self cmdSimpleReply:fun_ret magic:pcmd->cmd_magic];
            }
            break;
        }
        default:
            break;
    }
}

+ (unsigned long long)fastFolderSizeAtFSRef:(NSString *)path diskMode:(BOOL)diskMode {
    CFAbsoluteTime startTime = CFAbsoluteTimeGetCurrent();
    NSFileManager *fm = [NSFileManager defaultManager];
    NSDirectoryEnumerator *dirEnumerator = [fm enumeratorAtURL:[NSURL fileURLWithPath:path]
                                    includingPropertiesForKeys:nil
                                                       options:0
                                                  errorHandler:nil];
    NSUInteger totalSize = 0;

    for (NSURL *pathURL in dirEnumerator) {
        @autoreleasepool {
            NSString *resultPath = [pathURL path];
            struct stat fileStat;
            if (lstat([resultPath fileSystemRepresentation], &fileStat) != 0)
                continue;
            if (fileStat.st_mode & S_IFDIR)
                continue;

            if (diskMode) {
                if (fileStat.st_flags != 0)
                    totalSize += (((fileStat.st_size +
                            4096 - 1) / 4096) * 4096);
                else
                    totalSize += fileStat.st_blocks * 512;

            } else
                totalSize += fileStat.st_size;

            if (CFAbsoluteTimeGetCurrent() - startTime > 10)
                break;
        }
    }
    return totalSize;
}


// system() 无法获取 shell 执行结果
// 至于获取结果, 可以使用 use `fork` and one of the `exec` functions directly. 或者
// NSTask and NSPipe 可以执行普通权限shell,并且获取结果. (在 Daemon 中是普通权限吗? ->root 权限, NSFileManager也能删除敏感文件了.)


int kill_proc_if_match_keyword(mc_pipe_cmd *pcmd, mc_pipe_result **ppresult) {
    op_simple_int_with_string *kill_param_with_keyword = (op_simple_int_with_string *) (pcmd + 1);
    int pid = kill_param_with_keyword->i;
    NSString *keyword = [[NSString alloc]initWithUTF8String:kill_param_with_keyword->str];
    
    if(keyword.length <1){
        NSLog(@"%s stop kill process because key word is %@ ", __FUNCTION__, keyword);
        return -3;
    }
    
    
    char namebuf[PROC_PIDPATHINFO_MAXSIZE] = {0};
    char pathbuf[PROC_PIDPATHINFO_MAXSIZE] = {0};
    int ret1 = proc_name(pid, namebuf, sizeof(namebuf));
    int ret2 = proc_pidpath (pid, pathbuf, sizeof(pathbuf));
    
    NSString *procName;
    NSString *procPath;
    
    BOOL nameMath = FALSE;
    BOOL pathMath = FALSE;
    if (ret1 > 0){
        procName = [NSString stringWithUTF8String:namebuf];
        nameMath = procName.length > 0 ? [procName containsString:keyword]: FALSE;
    }
    if( ret2 > 0){
        procPath = [NSString stringWithUTF8String:pathbuf];
        pathMath = procPath.length > 0 ? [procPath containsString:keyword]: FALSE;
        
    }
    NSLog(@"%s kill pid is %d, keyword is %@, name is %@, path is %@", __FUNCTION__, pid, keyword, procName, procPath);
    
    if(!nameMath && !pathMath){
        NSLog(@"%s stop kill process because key word not match", __FUNCTION__);
        return -4;
    }
    
    // dont kill self
    int fun_ret = -1;
    if (pid != getpid()) {
        fun_ret = kill(pid, SIGKILL);
    }
    
    return fun_ret;
}
@end
