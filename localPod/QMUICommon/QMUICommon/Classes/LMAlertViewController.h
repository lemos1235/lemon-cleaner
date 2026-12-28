//
//  LMAlertViewController.h
//  Lemon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "QMBaseViewController.h"

/// 提示弹窗：左侧图标，右侧标题和说明，右下角两个按钮，高度随文字变化
@interface LMAlertViewController : QMBaseViewController

@property (nonatomic, readonly) NSTextField *titleLabel;
@property (nonatomic, readonly) NSTextField *descLabel;
@property (nonatomic, readonly) NSButton *okButton;
@property (nonatomic, readonly) NSButton *cancelButton;
@property (nonatomic, copy) void (^okButtonCallback)(void);

/// 以模态窗口显示在 viewController 所在窗口的中间，文字要在此之前设置好
- (void)showAlertViewAsModalStypeAt:(NSViewController *)viewController;

@end
