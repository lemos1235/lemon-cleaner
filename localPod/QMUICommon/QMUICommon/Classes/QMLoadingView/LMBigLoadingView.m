//
//  LMBigLoadingView.m
//  QMUICommon
//
//  Copyright © 2019 Tencent. All rights reserved.
//

#import "LMBigLoadingView.h"

@interface LMBigLoadingView ()
@property (nonatomic, strong) NSProgressIndicator *indicator;
@end

@implementation LMBigLoadingView

- (instancetype)initWithFrame:(NSRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _indicator = [[NSProgressIndicator alloc] init];
        _indicator.style = NSProgressIndicatorStyleSpinning;
        _indicator.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_indicator];
        [NSLayoutConstraint activateConstraints:@[
            [_indicator.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [_indicator.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        ]];
        [_indicator startAnimation:nil];
    }
    return self;
}

- (void)invalidate {
    [self.indicator stopAnimation:nil];
}

@end
