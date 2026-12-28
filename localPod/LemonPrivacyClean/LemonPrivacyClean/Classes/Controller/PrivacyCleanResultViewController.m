//
//  ResultViewController.m
//  LemonPrivacyClean
//
//  
//  Copyright © 2018年 tencent. All rights reserved.
//

#import "PrivacyCleanResultViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <Masonry/Masonry.h>
#import <QMUICommon/LMViewHelper.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMCoreFunction/NSColor+Extension.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import <QMUICommon/LMAppThemeHelper.h>

@interface PrivacyCleanResultViewController ()
@property(strong, nonatomic) LMToolPageView *page;

@end

@implementation PrivacyCleanResultViewController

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
    self.page = [[LMToolPageView alloc] initWithIcon:LMToolIconDone
                                               title:NSLocalizedStringFromTableInBundle(@"PrivacyCleanResultViewController_setupViews_cleanTitleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                desc:nil];
    [self.page addPrimaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"PrivacyCleanResultViewController_setupViews_cleanButton _3", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(cleanButtonClicked)];
    [self.page showInView:self.view];
}

- (void)viewWillAppear {
    [super viewWillAppear];
    // init 时就会加载视图，数量在那之后才设置
    if (_cleanNum > 0) {
        NSString *numberString = [NSString stringWithFormat:@"%ld", (long)_cleanNum];
        self.page.descLabel.stringValue = [NSString stringWithFormat:NSLocalizedStringFromTableInBundle(@"PrivacyCleanResultViewController_viewWillAppear_NSString_1", nil, [NSBundle bundleForClass:[self class]], @""), numberString];
    } else {
        self.page.descLabel.stringValue = NSLocalizedStringFromTableInBundle(@"PrivacyCleanResultViewController_viewWillAppear_cleanSubTitleLabel_2", nil, [NSBundle bundleForClass:[self class]], @"");
    }
}

// MARK: button action
- (void)cleanButtonClicked {
    [self.view.window.windowController close];
}


@end
