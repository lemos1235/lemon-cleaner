#ifdef __OBJC__
#import <Cocoa/Cocoa.h>
#else
#ifndef FOUNDATION_EXPORT
#if defined(__cplusplus)
#define FOUNDATION_EXPORT extern "C"
#else
#define FOUNDATION_EXPORT extern
#endif
#endif
#endif

#import "McCoreFunction.h"
#import "McCoreFunctionCommon.h"
#import "NSSavePanel+QMTemporaryRepair.h"
#import "CutBinary.h"
#import "McFunCleanFile.h"
#import "LanguageHelper.h"
#import "NSBundle+LMLanguage.h"
#import "LMReferenceDefines.h"
#import "LMDaemonStartupHelper.h"
#import "LMDaemonXPCProtocol.h"
#import "LMXpcClient.h"
#import "LMXpcClientManager.h"
#import "McLocalSoft.h"
#import "McLocalSoftManager.h"
#import "McApplicationScanner.h"
#import "McInputMethodScanner.h"
#import "McPluginScanner.h"
#import "McScanner.h"
#import "McPipeCmdStruct.h"
#import "McPipeStruct.h"
#import "CALayer+Extension.h"
#import "NSBezierPath+Extension.h"
#import "NSButton+Extension.h"
#import "NSColor+Extension.h"
#import "NSData+Extension.h"
#import "NSEvent+Extension.h"
#import "NSFileManager+Extension.h"
#import "NSFileManager+iCloudHelper.h"
#import "NSFont+Extension.h"
#import "NSImage+Extension.h"
#import "NSString+Extension.h"
#import "NSString+PathExtension.h"
#import "NSTextField+Extension.h"
#import "NSTimer+Extension.h"
#import "NSView+Extension.h"
#import "QMExtension.h"
#import "QMMethodSwapper.h"
#import "QMSigFileHandler.h"
#import "QMSafeMutableArray.h"
#import "LMAuthorizationManager.h"
#import "LMBookMark.h"
#import "MdlsToolsHelper.h"
#import "QMCryptUtility.h"
#import "QMDataCenter.h"
#import "QMFileClassification.h"
#import "QMFullDiskAccessManager.h"
#import "QMShellExcuteHelper.h"
#import "QMTimeHelp.h"
#import "STPrivilegedTask.h"

FOUNDATION_EXPORT double QMCoreFunctionVersionNumber;
FOUNDATION_EXPORT const unsigned char QMCoreFunctionVersionString[];

