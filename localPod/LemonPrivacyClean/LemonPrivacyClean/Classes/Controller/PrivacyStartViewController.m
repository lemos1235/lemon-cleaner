//
//  StartViewController.m
//  LemonPrivacyClean
//
//  
//  Copyright © 2018 tencent. All rights reserved.
//

#import "PrivacyStartViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import "PrivacyWindowController.h"
#import <Masonry/Masonry.h>
#import <QMCoreFunction/NSColor+Extension.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMUICommon/LMAppThemeHelper.h>

@interface PrivacyStartViewController ()

@end

@implementation PrivacyStartViewController

- (instancetype)init {
    self = [super init];
    if (self) {
        [self loadView];
    }

    return self;
}

- (void)loadView {
    NSRect rect = NSMakeRect(0, 0, 780, 482);
    NSView *view = [[NSView alloc] initWithFrame:rect];
    self.view = view;
    [self viewDidLoad];

}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
}


- (void)setupViews {
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconPrivacy
                                                          title:NSLocalizedStringFromTableInBundle(@"PrivacyStartViewController_setupViews_titleView_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:NSLocalizedStringFromTableInBundle(@"PrivacyStartViewController_setupViews_subTitleView_2", nil, [NSBundle bundleForClass:[self class]], @"")];
    [page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"PrivacyStartViewController_setupViews_startScanButton _3", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(scanButtonClicked)];
    [page showInView:self.view];
}

// MARK: button action
- (void)scanButtonClicked {
    PrivacyWindowController *windowController = self.view.window.windowController;
    if(windowController){
        [windowController showScanViewController];
    }
}

@end
