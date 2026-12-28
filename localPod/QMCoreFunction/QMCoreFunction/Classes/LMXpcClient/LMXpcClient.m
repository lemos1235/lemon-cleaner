//
//  LMXpcClient.m
//  AFNetworking
//
//  
//

#import "LMXpcClient.h"
#import <sys/types.h>
#import <sys/stat.h>
#import <sys/errno.h>
#import <sys/types.h>
#import <sys/mman.h>
#import <semaphore.h>
#import "LMXpcClientManager.h"


#define XPC_OVER_TIME  5
// mark: 函数声明
int executeXPCCommandQueueSync(mc_pipe_cmd *pcmd,
                               mc_pipe_result **ppresult,
                               xpc_operation *operation);

dispatch_queue_t xpcSyncQueue; //同步异步队列

void init_xpc(void){
    xpcSyncQueue = dispatch_queue_create("lemon_xpc_to_daemon_sync", DISPATCH_QUEUE_SERIAL);
}

void clean_after(mc_pipe_cmd *pcmd, mc_pipe_result *presult, xpc_operation *poperation)
{
    if(pcmd != NULL){
        free(pcmd);
    }
    if(presult != NULL){
        free(presult);
    }
    if(poperation != NULL){
        free(poperation);
    }
}

void operation_prepare(xpc_operation **ppoperation){
    
    xpc_operation * poperation = malloc(sizeof(xpc_operation));
    memset(poperation, 0, sizeof(xpc_operation));
    
    poperation->add_time = CFAbsoluteTimeGetCurrent();
    poperation->overtime = XPC_OVER_TIME;
    *ppoperation = poperation;
}

//封装普通的 return_data(只简单的取mc_pipe_result的cmd_ret当做返回值)
static int pack_normal_return_data(mc_pipe_cmd *pcmd, mc_pipe_result *presult,xpc_operation *poperation, int return_code) {
    if (return_code == -1 || presult == NULL)
    {
        clean_after(pcmd, presult, poperation);
        return -1;
    }
    
    int ret = presult->cmd_ret;
    clean_after(pcmd, presult, poperation);
    return ret;
}

// mark: unistall all  start...................


// mark : full disk access
// 判断守护进程是否有完全磁盘访问权限
// mark : kill process
// kill process
// mark : kill process with keyword
void kill_process_with_keyword_prepare(pid_t pid, const char *keyword, mc_pipe_cmd **ppcmd, xpc_operation **ppoperation){
    op_simple_int_with_string param = {0};
    param.i = pid;
    strncpy(param.str, keyword, sizeof(param.str) - 1);

    // total size
    int cmd_size = sizeof(mc_pipe_cmd) + sizeof(op_simple_int_with_string);
    mc_pipe_cmd *pcmd = (mc_pipe_cmd *)malloc(cmd_size);
    
    // set parameters
    pcmd->size = cmd_size;
    pcmd->cmd_magic = MCCMD_KILLPROC_WITH_KEY_WORD;
    memcpy(pcmd + 1, &param, sizeof(op_simple_int_with_string));
    *ppcmd = pcmd;
    
    operation_prepare(ppoperation);
    
}


// kill process
int _dm_kill_process_with_keyword(pid_t pid, const char *keyword)
{
    xpc_operation *operation = NULL;
    mc_pipe_cmd *pcmd = NULL;
    kill_process_with_keyword_prepare(pid, keyword, &pcmd, &operation);
    __block mc_pipe_result *presult = NULL;
    
    int return_code = executeXPCCommandQueueSync(pcmd, &presult, operation);
    return pack_normal_return_data(pcmd, presult, operation, return_code);
    
}

// mark: file action
void file_action_prepare(int action, int count, char *file_paths, int size, mc_pipe_cmd **ppcmd, xpc_operation **ppoperation ){
    int cmd_size = sizeof(mc_pipe_cmd) + sizeof(fileaction_param) + size - 1; // -1 是因为fileaction_param的path_start 相当于不占空间. 直接作为后面的file_paths的起始地址.
    
    // 整体的数据结构如下:
    // mc_pipe_cmd
    // fileaction_param
    // [file_str 数组]  strings 之间以一个 \0 作为分隔. count 记录 strings 的数量. 注意的是. file_strs的起始位置是fileaction_param->fileaction_param,而不是紧跟在
    // fileaction_param之后.
    
    mc_pipe_cmd *pcmd = (mc_pipe_cmd *)malloc(cmd_size);
    
    // set parameters
    pcmd->size = cmd_size;
    pcmd->cmd_magic = MCCMD_FILEACTION;
    
    fileaction_param *param = (fileaction_param *)(pcmd + 1);
    param->action = action;
    param->count = count;
    param->paths_size = size;
    memcpy(param->path_start, file_paths, size);
    
    *ppcmd = pcmd;
    
    operation_prepare(ppoperation);
    ;
}


// 文件操作(删除等). action:操作类型. count: 文件路径的数量. file_paths:多个文件路径合并成一条 string.(互相以\0分割), size: file_paths 这个 char*数组的长度.s
int _dm_file_action(int action, int count, char *file_paths, int size)
{
    xpc_operation *operation = NULL;
    mc_pipe_cmd *pcmd = NULL;
    file_action_prepare(action, count, file_paths, size, &pcmd, &operation);
    __block mc_pipe_result *presult = NULL;
    
    int return_code = executeXPCCommandQueueSync(pcmd, &presult, operation);
    return pack_normal_return_data(pcmd, presult, operation, return_code);
}

static void cut_action_prepare(int action, int count, char *file_paths, int size, mc_pipe_cmd **ppcmd, xpc_operation **ppoperation ,int arch) {
    int cmd_size = sizeof(mc_pipe_cmd) + sizeof(fileaction_param) + size - 1; // -1 是因为fileaction_param的path_start 相当于不占空间. 直接作为后面的file_paths的起始地址.

    // 整体的数据结构如下:
    // mc_pipe_cmd
    // fileaction_param
    // [file_str 数组]  strings 之间以一个 \0 作为分隔. count 记录 strings 的数量. 注意的是. file_strs的起始位置是fileaction_param->fileaction_param,而不是紧跟在
    // fileaction_param之后.

    mc_pipe_cmd *pcmd = (mc_pipe_cmd *)malloc(cmd_size);

    // set parameters
    pcmd->size = cmd_size;
    pcmd->cmd_magic = MCCMD_FILEACTION;

    fileaction_param *param = (fileaction_param *)(pcmd + 1);
    param->action = action;
    param->count = count;
    param->type = arch;
    param->paths_size = size;
    memcpy(param->path_start, file_paths, size);

    *ppcmd = pcmd;
    operation_prepare(ppoperation);
    ;
}

int _dm_cut_action(int action, int count, char *file_paths, int size, int arch)
{
    mc_pipe_cmd *pcmd = NULL;
    xpc_operation *operation = NULL;
    cut_action_prepare(action, count, file_paths, size, &pcmd, &operation, arch);

    __block mc_pipe_result *presult = NULL;
    int return_code = executeXPCCommandQueueSync(pcmd, &presult, operation);
    return pack_normal_return_data(pcmd, presult, operation, return_code);
}

//  move file
// mark: update app
// mark: process info
// 传 ** 的意义:  因为方法调用是值传递. 如果想修改 原值,需要 传入地址.  比如 int a = 0, 在另一个方法中调用 需传入 &a.
// 而对于 未初始化的结构体. 想在方法中进行初始化, 那么 需要修改的是 结构体的指针地址(int 类型). 而这个指针地址为了保证被修改,那么必须传入这个指针地址的指针. 否则 调用的方法中内部的修改对外部无效.
// 这里有个专有名词  : 参数作为返回值.
// 判断一个 指针 p == NULL, 相当于判断 p 这个变量的值是不是0.

// client exit
// fsmon_event
// set fan speed
//fix an info.plist file
// modify a plist file
// change owl device state
// get owl device process info
// change network info

// purgeMemory

// enable or disable launchd service
// unInstallPlist
static void get_file_info_prepare(mc_pipe_cmd ** ppcmd, const char *filePath, xpc_operation **ppoperation) {
    op_file_path param = {0};
    strncpy(param.szPath, filePath, sizeof(param.szPath) - 1);
    
    // total size
    int cmd_size = sizeof(mc_pipe_cmd) + sizeof(op_file_path);
    mc_pipe_cmd *pcmd = (mc_pipe_cmd *)malloc(cmd_size);
    
    // set parameters
    pcmd->size = cmd_size;
    pcmd->cmd_magic = MCCMD_GET_FILE_INFO;
    memcpy(pcmd + 1, &param, sizeof(op_file_path));
    *ppcmd = pcmd;
    
    operation_prepare(ppoperation);
}

static int pack_get_file_info(get_file_info **file_info, mc_pipe_cmd *pcmd, mc_pipe_result *presult, xpc_operation *poperation, int return_code) {
    if (return_code == -1 || presult == NULL )
    {
        clean_after(pcmd, presult, poperation);
        return -1;
    }
    
    // get procinfo list
    int ret = presult->cmd_ret;
    if (ret > 0)
    {
        get_file_info *pinfo = (get_file_info *)malloc(sizeof(get_file_info));
        memcpy(pinfo, (get_file_info *)(presult + 1), sizeof(get_file_info));
        
        *file_info = pinfo;
    }
    
    clean_after(pcmd, presult, poperation);
    return ret;
}
int _getFileInfo(const char *filePath, get_file_info **file_info)
{
    if (file_info == NULL)
        return -1;
    
    // parameter
    mc_pipe_cmd *pcmd = NULL;
    xpc_operation *operation = NULL;
    get_file_info_prepare(&pcmd, filePath, &operation);
    __block mc_pipe_result *presult = NULL;
    
    int return_code = executeXPCCommandQueueSync(pcmd, &presult, operation);
    return pack_get_file_info(file_info, pcmd, presult, operation, return_code);
}

// mark : uninstall kext with bundle id
//  uninstall kext with bundle id
// mark : uninstall kext with path
//  uninstall kext with path
//MARK: remove pkg info
//  rm pkginfo with path
// mark : remove login item
// loginItem: 登录项的名字.
//get lemon loginfo
//pf is control the ipfw(or iptable)
// stat port using info(through lsof)
// mark:  xpc sync  async
int _executeXPCCommand(mc_pipe_cmd *pcmd,
                       mc_pipe_result **ppresult,
                       int overtime)
{
    if (pcmd == NULL){
        return -1;
    }
    NSData *pdata = [NSData dataWithBytes:(void*)pcmd length:pcmd->size];
    NSData *rdata = [[LMXpcClientManager sharedInstance] executeXPCCommandSync:pdata  magic:pcmd->cmd_magic overtime:overtime];
    
    // 守护进程拒绝命令时会回空数据
    if (rdata.length < sizeof(mc_pipe_result)) {
        return -1;
    }
    mc_pipe_result *presult = (mc_pipe_result *)[rdata bytes];
    if (presult->size < (int)sizeof(mc_pipe_result) || (NSUInteger)presult->size > rdata.length) {
        return -1;
    }
    int ret = presult->cmd_ret;
    
    mc_pipe_result *tresult;
    tresult = (mc_pipe_result *)malloc(presult->size);
    memcpy(tresult, presult, presult->size);
    *ppresult = tresult;
    return ret;
}
// return -2 :获取执行权的时候已经超时.
int executeXPCCommandQueueSync(mc_pipe_cmd *pcmd,
                               mc_pipe_result **ppresult,
                               xpc_operation *poperation)
{
    dispatch_semaphore_t semaphore = dispatch_semaphore_create(0);
    __block int return_code = 0;
    __block bool isComplete = NO;
    NSLock *lock = [[NSLock alloc] init];
    dispatch_async(xpcSyncQueue, ^{
        [lock lock];
        if(isComplete){ //已经超时了, 不应该继续向下运行(executeXPCCommandQueueSync函数已经返回,不再需要封装数据).
            [lock unlock];
            return ;
        }
        // 这里可能会触发问题. 多线程中. 当执行到这句的时候,有可能同时dispatch_semaphore_wait触发(超时后继续运行). 所以通过加锁保证原子性和可见性.
        
        
        // 执行前判断下是否超时.
        poperation->start_time = CFAbsoluteTimeGetCurrent();
        CFAbsoluteTime beforeExecuteDuration = poperation->start_time - poperation->add_time;
        if(beforeExecuteDuration > poperation->overtime && beforeExecuteDuration > 0){
            NSLog(@"executeXPCCommandQueueSync stop : wait too much time %f to execute self", beforeExecuteDuration);
            return_code = -2;
            dispatch_semaphore_signal(semaphore);
            [lock unlock];
            return ;
        }
        NSLog(@"_executeXPCCommand");
        return_code = _executeXPCCommand(pcmd, ppresult, poperation->overtime);
        NSLog(@"return_code-->%d",return_code);
        dispatch_semaphore_signal(semaphore);
        isComplete = YES;
        [lock unlock];
        
    });
    
    dispatch_semaphore_wait(semaphore, dispatch_time(DISPATCH_TIME_NOW, (int64_t)(poperation->overtime * NSEC_PER_SEC)));  //有可能超时自动唤醒.这时候还没有执行上面的 block 方法.
    
    [lock lock];
    if(!isComplete){  // 超时返回时
        isComplete = YES;
        return_code = -1;
    }
    
    // 结束时打印下执行时间.
    poperation->end_time = CFAbsoluteTimeGetCurrent();
    //CFAbsoluteTime duration = poperation->end_time - poperation->add_time;
    //NSLog(@"executeXPCCommandQueueSync :execute cost time: %f, add at: %f, start at: %f, end at: %f ",duration, poperation->add_time, poperation->start_time, poperation->end_time);
    
    [lock unlock];
    return return_code;
}
