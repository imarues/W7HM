#import <Foundation/Foundation.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#include <string.h>
#include <stdlib.h>

static const char * const EXPECTED_CORE_TOKEN = "com.wahm.core.v1.9B2D4E61";
static const char * const EXPECTED_TELEGRAM_URL = "https://t.me/ipappiraq";
static const char * const EXPECTED_LIBRARY_URL = "https://t.me/ipappiraq";
static const char * const EXPECTED_HELP_URL = "https://t.me/vipmahd";
static const char * const EXPECTED_VIDEO_SHA256 = "389139c770c64b9618beadc59ae3af276cc1ec3b3e039a1c6668d919680e2748";
static const char * const EXPECTED_POSTER_SHA256 = "be4b21d43793e19f353a75ea725da944d99a8646bc510c06d732092bc86bc73a";
static const char * const EXPECTED_VIDEO_FILENAME = "WAHM.mp4";
static const char * const EXPECTED_POSTER_FILENAME = "WAHMPoster.jpg";
static const char * const EXPECTED_SELF_TOKEN = "com.wahm.guard.AppSupportKit.v1.C84E217B";
static const char * const EXPECTED_OTHER_TOKEN = "com.wahm.guard.UIRuntime.v1.6A3F0C91";
__attribute__((visibility("default"))) const char *AppSupportKitIdentity(void) {
    return EXPECTED_SELF_TOKEN;
}

typedef const char *(*StringIdentityFunction)(void);

static NSString *FindImageByLastComponent(NSString *lastComponent) {
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char *raw = _dyld_get_image_name(i);
        if (!raw) continue;
        NSString *path = [NSString stringWithUTF8String:raw];
        if ([[path lastPathComponent] isEqualToString:lastComponent]) return path;
    }
    return nil;
}

static NSString *FindFrameworkImage(NSString *frameworkName,
                                    NSString *executableName) {
    NSString *suffix = [NSString stringWithFormat:@"/%@.framework/%@",
                        frameworkName, executableName];
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char *raw = _dyld_get_image_name(i);
        if (!raw) continue;
        NSString *path = [NSString stringWithUTF8String:raw];
        if ([path hasSuffix:suffix]) return path;
    }
    return nil;
}

static BOOL FrameworkBundleIsValid(NSString *imagePath,
                                   NSString *identifier,
                                   NSString *executable) {
    if (!imagePath) return NO;
    NSBundle *bundle = [NSBundle bundleWithPath:[imagePath stringByDeletingLastPathComponent]];
    if (!bundle) return NO;

    NSString *actualIdentifier =
        [bundle objectForInfoDictionaryKey:@"CFBundleIdentifier"];
    NSString *actualExecutable =
        [bundle objectForInfoDictionaryKey:@"CFBundleExecutable"];

    return [actualIdentifier isEqualToString:identifier] &&
           [actualExecutable isEqualToString:executable];
}

static BOOL SymbolMatches(const char *symbolName, const char *expectedValue) {
    StringIdentityFunction fn =
        (StringIdentityFunction)dlsym(RTLD_DEFAULT, symbolName);
    if (!fn) return NO;

    const char *value = fn();
    return value && strcmp(value, expectedValue) == 0;
}

static BOOL VerifyWahmCore(void) {
    NSString *corePath = FindImageByLastComponent(@"Wahm.dylib");
    if (!corePath) return NO;

    if (!SymbolMatches("WahmIdentity", EXPECTED_CORE_TOKEN)) return NO;
    if (!SymbolMatches("WahmTelegramURL", EXPECTED_TELEGRAM_URL)) return NO;
    if (!SymbolMatches("WahmLibraryURL", EXPECTED_LIBRARY_URL)) return NO;
    if (!SymbolMatches("WahmHelpURL", EXPECTED_HELP_URL)) return NO;
    if (!SymbolMatches("WahmVideoSHA256", EXPECTED_VIDEO_SHA256)) return NO;
    if (!SymbolMatches("WahmPosterSHA256", EXPECTED_POSTER_SHA256)) return NO;
    if (!SymbolMatches("WahmVideoFilename", EXPECTED_VIDEO_FILENAME)) return NO;
    if (!SymbolMatches("WahmPosterFilename", EXPECTED_POSTER_FILENAME)) return NO;

    return YES;
}

static BOOL VerifySelfAndCompanion(void) {
    NSString *selfPath = FindFrameworkImage(@"AppSupportKit", @"AppSupportKit");
    NSString *otherPath = FindFrameworkImage(@"UIRuntime", @"UIRuntime");

    if (!FrameworkBundleIsValid(selfPath,
                                @"com.wahm.guard.AppSupportKit",
                                @"AppSupportKit")) return NO;

    if (!FrameworkBundleIsValid(otherPath,
                                @"com.wahm.guard.UIRuntime",
                                @"UIRuntime")) return NO;

    if (!SymbolMatches("AppSupportKitIdentity", EXPECTED_SELF_TOKEN)) return NO;
    if (!SymbolMatches("UIRuntimeIdentity", EXPECTED_OTHER_TOKEN)) return NO;

    return YES;
}

static BOOL VerifyEverything(void) {
    return VerifyWahmCore() && VerifySelfAndCompanion();
}

static void IntegrityTick(void) {
    if (!VerifyEverything()) {
        abort();
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(1.25 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        IntegrityTick();
    });
}

__attribute__((constructor))
static void AppSupportKitInitialize(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(3.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        IntegrityTick();
    });
}
