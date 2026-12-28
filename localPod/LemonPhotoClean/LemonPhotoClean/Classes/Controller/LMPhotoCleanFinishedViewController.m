//
//  LMPhotoCleanFinishedViewController.m
//  LemonPhotoCleaner
//
//  
//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMPhotoCleanFinishedViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/LMViewHelper.h>
#import "LMPhotoCleanerWndController.h"

@interface LMPhotoCleanFinishedViewController ()
@end

@implementation LMPhotoCleanFinishedViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    NSString *description = [NSString stringWithFormat:NSLocalizedStringFromTableInBundle(@"LMPhotoCleanFinishedViewController_viewDidLoad_description _3", nil, [NSBundle bundleForClass:[self class]], @""),(long)self.deleteCount];
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconDone
                                                          title:NSLocalizedStringFromTableInBundle(@"LMPhotoCleanFinishedViewController_viewDidLoad_title", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:description];
    [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMPhotoCleanFinishedViewController_viewDidLoad_1553065843_2", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(actionFinish)];
    [page showInView:self.view];
}

- (void)actionFinish {
    [self.view.window.windowController showAddView];

}

@end
