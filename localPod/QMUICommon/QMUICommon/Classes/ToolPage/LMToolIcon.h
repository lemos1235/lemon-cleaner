//
//  LMToolIcon.h
//  QMUICommon
//

#import <Cocoa/Cocoa.h>

typedef NS_ENUM(NSInteger, LMToolIconKind) {
    LMToolIconBigFile,
    LMToolIconDuplicate,
    LMToolIconPhoto,
    LMToolIconPrivacy,
    LMToolIconDisk,
    LMToolIconDone,         // 清理完成
    LMToolIconPermission,   // 权限提示
    LMToolIconWarning,
};

/// 首页、工具窗口和提示弹窗共用的图标：渐变圆角底 + 白色 SF Symbols
@interface LMToolIcon : NSObject

+ (NSImage *)imageWithKind:(LMToolIconKind)kind size:(CGFloat)size;

/// className 为 ToolConfig.plist 中工具窗口的类名
+ (NSImage *)imageWithToolClassName:(NSString *)className size:(CGFloat)size;

@end
