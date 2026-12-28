//
//  LMDuplicateFileNotFoundViewController.m
//  LemonDuplicateFile
//
//  Created by tencent on 2018/8/28.
//  Copyright © 2018年 tencent. All rights reserved.
//

#import "LMDuplicateFileNotFoundViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/LMViewHelper.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import "LMDuplicateWindowController.h"
#import <QMUICommon/LMAppThemeHelper.h>
@implementation LMDuplicateFileNotFoundViewController

- (void)loadView {
    NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
    self.view = view;
    self.title = @"";
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSString *title = _isScanCancel ? NSLocalizedStringFromTableInBundle(@"LMDuplicateFileNotFoundViewController_viewWillAppear_descLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                    : NSLocalizedStringFromTableInBundle(@"LMDuplicateFileNotFoundViewController_viewWillAppear_descLabel_2", nil, [NSBundle bundleForClass:[self class]], @"");
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconDuplicate title:title desc:nil];
    [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMDuplicateFileNotFoundViewController_initView_button _1", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(turnToSelectFileController)];
    [page showInView:self.view];
}

- (void)turnToSelectFileController {
    LMDuplicateWindowController *windowController = self.view.window.windowController;
    if(windowController){
        [windowController showBaseViewController];
    }
}

@end
