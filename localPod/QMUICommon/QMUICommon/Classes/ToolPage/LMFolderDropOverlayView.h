//
//  LMFolderDropOverlayView.h
//  QMUICommon
//

#import <Cocoa/Cocoa.h>

/// 拖入文件夹时覆盖在页面上的虚线框提示，默认隐藏
@interface LMFolderDropOverlayView : NSView

- (instancetype)initWithText:(NSString *)text;
- (void)showInView:(NSView *)view;

@end
