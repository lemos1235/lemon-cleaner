//
//  FullDiskAccessPermissionViewController.h
//  Lemon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import "LMAlertViewController.h"

/// 提示用户开启“完全磁盘访问权限”
@interface FullDiskAccessPermissionViewController : LMAlertViewController

/// 没有权限，并且从未提示过
+ (BOOL)needShowRequestFullDiskAccessPermissionAlert;

/// 没有权限时弹出提示并返回 YES
+ (BOOL)showFullDiskAccessRequestIfNeededWithParentController:(NSViewController *)parentController;

@end
