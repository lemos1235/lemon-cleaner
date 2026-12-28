//
//  LMDuplicateCleanedViewController.m
//  LemonDuplicateFile
//
//  Created by tencent on 2018/8/26.
//  Copyright © 2018年 tencent. All rights reserved.
//

#import "LMDuplicateCleanResultViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/LMViewHelper.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMCoreFunction/NSColor+Extension.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import "LMDuplicateWindowController.h"
#import "SizeHelper.h"
#import <QMUICommon/LMAppThemeHelper.h>

@implementation LMDuplicateCleanResultViewController

- (void)loadView {
    NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
    self.view = view;
    self.title = @"";
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSString *desc = NSLocalizedStringFromTableInBundle(@"LMDuplicateCleanResultViewController_viewWillAppear_cleanSubTitleLabel_2", nil, [NSBundle bundleForClass:[self class]], @"");
    if (self.cleanSize > 0) {
        desc = [NSString stringWithFormat:NSLocalizedStringFromTableInBundle(@"LMDuplicateCleanResultViewController_viewWillAppear_NSString_1", nil, [NSBundle bundleForClass:[self class]], @""), [SizeHelper getFileSizeStringBySize:self.cleanSize]];
    }
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconDone
                                                          title:NSLocalizedStringFromTableInBundle(@"LMDuplicateCleanResultViewController_initView_cleanTitleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:desc];
    [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMDuplicateCleanResultViewController_initView_cleanButton _3", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(turnToSelectFileController)];
    [page showInView:self.view];
}

- (void)turnToSelectFileController {
    LMDuplicateWindowController *windowController = self.view.window.windowController;
    if(windowController){
        [windowController showBaseViewController];
    }
}

- (void)windowClose {
    [self.view.window close];
}
@end
