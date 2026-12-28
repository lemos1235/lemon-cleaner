//
//  NSString+PathExtension.m
//  QMCoreFunction
//
//  
//  Copyright © 2019 Tencent. All rights reserved.
//

#import "NSString+PathExtension.h"
#import "McCoreFunction.h"
#import "NSString+Extension.h"

@implementation NSString (Path)
- (NSString *)stringByExpandingTildeInPathIgnoreSandbox{
    
    NSString *tempValue;
    tempValue = [self stringByExpandingTildeInPath];
    return tempValue;
}
@end
