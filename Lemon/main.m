//
//  main.m
//  Lemon
//

//  Copyright © 2018  Tencent. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <QMCoreFunction/NSBundle+LMLanguage.h>
#import <QMCoreFunction/LanguageHelper.h>

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        NSString *language = [LanguageHelper getCurrentUserLanguage];
        if (language != nil) {
            //hook 主工程多语言
            [NSBundle setLanguage:language bundle:[NSBundle mainBundle]];
        }
    }
    return NSApplicationMain(argc, argv);
}
