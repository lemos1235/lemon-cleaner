//
//  LMXpcClient.h
//  AFNetworking
//
//  
//

#import "McPipeStruct.h"

typedef struct
{
    CFAbsoluteTime add_time;
    CFAbsoluteTime start_time;
    CFAbsoluteTime end_time;
    CFAbsoluteTime overtime;  //超时时间
}xpc_operation;

typedef void(^block_v_i)(int);
typedef void(^block_v_i_proc)(int,ProcessInfo_t*);
typedef void(^block_v_i_kfs)(int,kfs_result_Data *);

void init_xpc(void);

// uninstall castle !!!  sync


// kill process

int _dm_kill_process_with_keyword(pid_t pid, const char *keyword);

int _dm_cut_action(int action, int count, char *file_paths, int size, int arch);

// file action
int _dm_file_action(int action, int count, char *file_paths, int size);

// move file


// update app


// process info


// fsmon event


// client exit


// set fan speed


//fix an info.plist file

// modify a plist file


// 摄像头或音频接口


int _getFileInfo(const char *filePath, get_file_info **file_info);


//get lemon loginfo

//pf is control the ipfw(or iptable)

// stat port using info(through lsof)


