//
//  FullDiskAccessPermissionViewController.m
//  Lemon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import "FullDiskAccessPermissionViewController.h"
#import "LMPermissionGuideWndController.h"
#import <QMCoreFunction/QMFullDiskAccessManager.h>

#define IS_SHOW_REQUEST_FULL_DISK_PERMISSION_AT_BEGIN @"is_show_request_full_disk_permission_at_begin"

@implementation FullDiskAccessPermissionViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.titleLabel.stringValue = [self localized:@"FullDiskAccess_alert_title"];
    self.descLabel.stringValue = [self localized:@"FullDiskAccess_alert_desc"];
    self.okButton.title = [self localized:@"GetFullDiskPremission_Button_OK_10_15"];
    self.cancelButton.title = [self localized:@"GetFullDiskPremission_Button_Cancel_10_15"];

    __weak typeof(self) weakSelf = self;
    self.okButtonCallback = ^{
        [LMPermissionGuideWndController showFullDiskAccessGuideCenteredOnWindow:weakSelf.view.window];
    };
}

- (NSString *)localized:(NSString *)key {
    return NSLocalizedStringFromTableInBundle(key, nil, [NSBundle bundleForClass:[FullDiskAccessPermissionViewController class]], nil);
}

+ (BOOL)isAuthorized {
    return [QMFullDiskAccessManager getFullDiskAuthorationStatus] == QMFullDiskAuthorationStatusAuthorized;
}

+ (BOOL)needShowRequestFullDiskAccessPermissionAlert {
    return ![self isAuthorized] && ![[NSUserDefaults standardUserDefaults] boolForKey:IS_SHOW_REQUEST_FULL_DISK_PERMISSION_AT_BEGIN];
}

+ (BOOL)showFullDiskAccessRequestIfNeededWithParentController:(NSViewController *)parentController {
    if ([self isAuthorized]) {
        return NO;
    }
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:IS_SHOW_REQUEST_FULL_DISK_PERMISSION_AT_BEGIN];
    [[[self alloc] init] showAlertViewAsModalStypeAt:parentController];
    return YES;
}

@end
