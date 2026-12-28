//
//  LMCodeIdentity.m
//  Lemon / LemonDaemon 共用
//

#import "LMCodeIdentity.h"
#import <Security/Security.h>
#import <sys/acl.h>
#import <sys/stat.h>

static const SecCSFlags kStrictFlags = kSecCSStrictValidate | kSecCSCheckNestedCode | kSecCSCheckAllArchitectures;

static NSString *copyRequirementString(SecStaticCodeRef code)
{
    SecRequirementRef requirement = NULL;
    OSStatus status = SecCodeCopyDesignatedRequirement(code, kSecCSDefaultFlags, &requirement);
    if (status != errSecSuccess || requirement == NULL) {
        NSLog(@"[security] SecCodeCopyDesignatedRequirement failed: %d", (int)status);
        return nil;
    }
    CFStringRef text = NULL;
    status = SecRequirementCopyString(requirement, kSecCSDefaultFlags, &text);
    CFRelease(requirement);
    return status == errSecSuccess ? CFBridgingRelease(text) : nil;
}

static SecRequirementRef createRequirement(NSString *text)
{
    SecRequirementRef requirement = NULL;
    if (text.length == 0 ||
        SecRequirementCreateWithString((__bridge CFStringRef)text, kSecCSDefaultFlags, &requirement) != errSecSuccess) {
        NSLog(@"[security] invalid requirement: %@", text);
        return NULL;
    }
    return requirement;
}

NSString *LMRequirementOfBundle(NSString *bundlePath)
{
    SecStaticCodeRef code = NULL;
    OSStatus status = SecStaticCodeCreateWithPath((__bridge CFURLRef)[NSURL fileURLWithPath:bundlePath], kSecCSDefaultFlags, &code);
    if (status != errSecSuccess || code == NULL) {
        NSLog(@"[security] SecStaticCodeCreateWithPath failed: %d, path: %@", (int)status, bundlePath);
        return nil;
    }
    NSString *result = nil;
    status = SecStaticCodeCheckValidity(code, kStrictFlags, NULL);
    if (status == errSecSuccess) {
        result = copyRequirementString(code);
    } else {
        NSLog(@"[security] signature invalid: %d, path: %@", (int)status, bundlePath);
    }
    CFRelease(code);
    return result;
}

BOOL LMBundleSatisfiesRequirement(NSString *bundlePath, NSString *requirementText)
{
    SecRequirementRef requirement = createRequirement(requirementText);
    if (requirement == NULL) {
        return NO;
    }
    SecStaticCodeRef code = NULL;
    OSStatus status = SecStaticCodeCreateWithPath((__bridge CFURLRef)[NSURL fileURLWithPath:bundlePath], kSecCSDefaultFlags, &code);
    if (status == errSecSuccess) {
        status = SecStaticCodeCheckValidity(code, kStrictFlags, requirement);
        CFRelease(code);
    }
    CFRelease(requirement);
    if (status != errSecSuccess) {
        NSLog(@"[security] bundle does not satisfy requirement: %d, path: %@", (int)status, bundlePath);
    }
    return status == errSecSuccess;
}

NSString *LMRequirementOfSelf(void)
{
    SecCodeRef code = NULL;
    if (SecCodeCopySelf(kSecCSDefaultFlags, &code) != errSecSuccess) {
        return nil;
    }
    SecStaticCodeRef staticCode = NULL;
    OSStatus status = SecCodeCopyStaticCode(code, kSecCSDefaultFlags, &staticCode);
    CFRelease(code);
    if (status != errSecSuccess) {
        return nil;
    }
    NSString *result = copyRequirementString(staticCode);
    CFRelease(staticCode);
    return result;
}

static BOOL isLockedByRoot(NSString *path)
{
    struct stat st;
    if (lstat(path.fileSystemRepresentation, &st) != 0 || st.st_uid != 0) {
        return NO;
    }
    if (S_ISLNK(st.st_mode)) {
        return YES;
    }
    if (st.st_mode & (S_IWGRP | S_IWOTH)) {
        return NO;
    }
    acl_t acl = acl_get_link_np(path.fileSystemRepresentation, ACL_TYPE_EXTENDED);
    if (acl != NULL) {
        acl_free(acl);
        return NO;
    }
    return YES;
}

BOOL LMBundleIsLockedByRoot(NSString *bundlePath)
{
    if (!isLockedByRoot(bundlePath)) {
        return NO;
    }
    __block BOOL failed = NO;
    NSDirectoryEnumerator *enumerator = [[NSFileManager defaultManager] enumeratorAtURL:[NSURL fileURLWithPath:bundlePath]
                                                             includingPropertiesForKeys:nil
                                                                                options:0
                                                                           errorHandler:^BOOL(NSURL *url, NSError *error) {
        failed = YES;
        return NO;
    }];
    for (NSURL *url in enumerator) {
        if (!isLockedByRoot(url.path)) {
            NSLog(@"[security] not locked by root: %@", url.path);
            return NO;
        }
    }
    return enumerator != nil && !failed;
}

static BOOL isBundleOfProcessTrusted(SecCodeRef code, SecRequirementRef requirement)
{
    SecStaticCodeRef staticCode = NULL;
    if (SecCodeCopyStaticCode(code, kSecCSDefaultFlags, &staticCode) != errSecSuccess) {
        return NO;
    }
    CFURLRef url = NULL;
    BOOL trusted = SecCodeCopyPath(staticCode, kSecCSDefaultFlags, &url) == errSecSuccess
        && LMBundleIsLockedByRoot(((__bridge NSURL *)url).path)
        && SecStaticCodeCheckValidity(staticCode, kStrictFlags, requirement) == errSecSuccess;
    if (url != NULL) {
        CFRelease(url);
    }
    CFRelease(staticCode);
    return trusted;
}

BOOL LMProcessSatisfiesRequirement(audit_token_t token, NSString *requirementText)
{
    SecRequirementRef requirement = createRequirement(requirementText);
    if (requirement == NULL) {
        return NO;
    }
    // 用 audit token 而不是 pid 定位进程，避免 pid 复用攻击
    NSDictionary *attributes = @{(__bridge NSString *)kSecGuestAttributeAudit : [NSData dataWithBytes:&token length:sizeof(token)]};
    SecCodeRef code = NULL;
    OSStatus status = SecCodeCopyGuestWithAttributes(NULL, (__bridge CFDictionaryRef)attributes, kSecCSDefaultFlags, &code);
    if (status == errSecSuccess) {
        status = SecCodeCheckValidity(code, kSecCSDefaultFlags, requirement);
        if (status == errSecSuccess && !isBundleOfProcessTrusted(code, requirement)) {
            status = errSecCSBadResource;
        }
        CFRelease(code);
    }
    CFRelease(requirement);
    if (status != errSecSuccess) {
        NSLog(@"[security] client rejected: %d", (int)status);
    }
    return status == errSecSuccess;
}
