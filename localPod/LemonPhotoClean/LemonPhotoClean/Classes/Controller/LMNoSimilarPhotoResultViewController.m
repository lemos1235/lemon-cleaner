//
//  LMNoSimilarPhotoResultViewController.m
//  LemonPhotoCleaner
//
//  
//  Copyright © 2018年 Tencent. All rights reserved.
//

#import "LMNoSimilarPhotoResultViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/LMViewHelper.h>
#import "LMPhotoCleanerWndController.h"

@interface LMNoSimilarPhotoResultViewController ()
@end

@implementation LMNoSimilarPhotoResultViewController

- (void)loadView {
    self.view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconPhoto title:self.descriptionString desc:nil];
    [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMNoSimilarPhotoResultViewController_viewDidLoad_1553065843_2", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(actionFinish)];
    [page showInView:self.view];
}

- (void)actionFinish {
    [self.view.window.windowController showAddView];
}

@end
