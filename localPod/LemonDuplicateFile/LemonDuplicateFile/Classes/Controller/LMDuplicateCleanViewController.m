//
//  LMDuplicateCleanViewController.m
//  LemonDuplicateFile
//
//  Created by tencent on 2024/3/11.
//

#import "LMDuplicateCleanViewController.h"
#import <QMUICommon/LMToolPageView.h>
#import <Masonry/Masonry.h>
#import "QMDuplicateFiles.h"
#import <QMUICommon/QMProgressView.h>
#import <QMUICommon/LMViewHelper.h>
#import <QMUICommon/NSFontHelper.h>
#import <QMUICommon/LMBorderButton.h>
#import <QMCoreFunction/QMFileClassification.h>
#import <QMCoreFunction/NSImage+Extension.h>
#import "QMDuplicateItemManager.h"
#import <QMUICommon/LMAppThemeHelper.h>
#import "LMDuplicateCleanResultViewController.h"


@interface LMDuplicateCleanViewController ()

@property(strong, nonatomic) QMProgressView *cleanProgressView;
@property(strong, nonatomic) NSTextField *cleanProgressTextField;

@end

@implementation LMDuplicateCleanViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
}

- (void)loadView {
    NSView *view = [[NSView alloc] initWithFrame:NSMakeRect(0, 0, 780, 482)];
    self.view = view;
}

- (void)setupViews {
    LMToolPageView *page = [[LMToolPageView alloc] initWithIcon:LMToolIconDuplicate
                                                          title:NSLocalizedStringFromTableInBundle(@"LMDuplicateCleanViewController_setupTextViews_titleLabel_1", nil, [NSBundle bundleForClass:[self class]], @"")
                                                           desc:nil];
    self.cleanProgressTextField = page.descLabel;
    self.cleanProgressView = [page addProgressView];
    [page addSecondaryButtonWithTitle:NSLocalizedStringFromTableInBundle(@"LMDuplicateScanViewController_setupTextViews_cancelButton_2", nil, [NSBundle bundleForClass:[self class]], @"") target:self action:@selector(cancelButtonClick)];
    [page showInView:self.view];
}

#pragma mark - cancel button

- (void)cancelButtonClick {
    LMDuplicateWindowController *windowController = self.view.window.windowController;
    [windowController.itemManager cancelCleaning];
}

#pragma mark - QMDuplicateItemManagerDelegate

- (void)cleanDuplicateItemBegin {
    NSLog(@"%s", __func__);
}

- (void)cleanDuplicateItem:(NSString *)path currentIndex:(NSInteger)index totalItemCounts:(NSInteger)total {
    dispatch_async(dispatch_get_main_queue(), ^{
        float progressValue = (index + 1)/fmax(total, 1.0);
        progressValue = fmax(0, progressValue);
        progressValue = fmin(1.0, progressValue);
        [self.cleanProgressView setValue:(progressValue)];

        self.cleanProgressTextField.stringValue = path ? path : @"";
    });
}

- (void)cleanDuplicateItemEnd:(uint64)cleanSize {
    NSLog(@"%s", __func__);
    dispatch_async(dispatch_get_main_queue(), ^{
        LMDuplicateCleanResultViewController *controller = [[LMDuplicateCleanResultViewController alloc] init];
        controller.cleanSize = cleanSize;
        self.view.window.contentViewController = controller;
    });
}

@end
