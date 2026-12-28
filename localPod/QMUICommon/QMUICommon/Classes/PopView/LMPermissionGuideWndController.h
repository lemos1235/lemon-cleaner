//
//  LMPermissionGuideWndController.h
//  QMUICommon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import <Cocoa/Cocoa.h>

/// 权限引导窗口：说明用途并列出操作步骤，“前往设置”打开系统设置
@interface LMPermissionGuideWndController : NSWindowController

/// 点击“前往设置”时执行
@property (nonatomic, copy) void (^settingAction)(void);
/// 点击“完成”时执行
@property (nonatomic, copy) void (^finishAction)(void);
/// 是否已授权。没有设置时，点击过“前往设置”就显示“完成”
@property (nonatomic, copy) BOOL (^isGranted)(void);

- (instancetype)initWithTitle:(NSString *)title desc:(NSString *)desc steps:(NSArray<NSString *> *)steps;

/// 在 window 中间以模态方式显示，关闭后返回
- (void)runModalCenteredOnWindow:(NSWindow *)window;

/// 显示“完全磁盘访问权限”的引导
+ (void)showFullDiskAccessGuideCenteredOnWindow:(NSWindow *)window;
+ (void)closeFullDiskAccessGuide;

@end
