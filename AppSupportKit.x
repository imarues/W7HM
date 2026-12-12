#import <Foundation/Foundation.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#include <string.h>
#include <stdlib.h>

static const char * const EXPECTED_CORE_TOKEN = "com.appipairaq.core.v1.9B2D4E61";
static const char * const EXPECTED_TELEGRAM_URL = "https://t.me/ipappiraq";
static const char * const EXPECTED_LIBRARY_URL = "https://t.me/ipappiraq";
static const char * const EXPECTED_HELP_URL = "https://t.me/vipmahd";
static const char * const EXPECTED_VIDEO_SHA256 = "15d2fe586a8d96d721707ccd11052c73ff8bbf1df95e4bed31267048ac1818a8";
static const char * const EXPECTED_POSTER_SHA256 = "87dce86004bf5bacec71b712cc4f615eb1d6169ca817f9497cbaf2ea645a5f8b";
static const char * const EXPECTED_VIDEO_FILENAME = "appipairaq.mp4";
static const char * const EXPECTED_POSTER_FILENAME = "appipairaqPoster.jpg";
static const char * const EXPECTED_SELF_TOKEN = "com.appipairaq.guard.AppSupportKit.v1.C84E217B";
static const char * const EXPECTED_OTHER_TOKEN = "com.appipairaq.guard.UIRuntime.v1.6A3F0C91";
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

static BOOL VerifyAppIpaIraqCore(void) {
    NSString *corePath = FindImageByLastComponent(@"SideloadUiFix.dylib");
    if (!corePath) return NO;

    if (!SymbolMatches("AppIpaIraqIdentity", EXPECTED_CORE_TOKEN)) return NO;
    if (!SymbolMatches("AppIpaIraqTelegramURL", EXPECTED_TELEGRAM_URL)) return NO;
    if (!SymbolMatches("AppIpaIraqLibraryURL", EXPECTED_LIBRARY_URL)) return NO;
    if (!SymbolMatches("AppIpaIraqHelpURL", EXPECTED_HELP_URL)) return NO;
    if (!SymbolMatches("AppIpaIraqVideoSHA256", EXPECTED_VIDEO_SHA256)) return NO;
    if (!SymbolMatches("AppIpaIraqPosterSHA256", EXPECTED_POSTER_SHA256)) return NO;
    if (!SymbolMatches("AppIpaIraqVideoFilename", EXPECTED_VIDEO_FILENAME)) return NO;
    if (!SymbolMatches("AppIpaIraqPosterFilename", EXPECTED_POSTER_FILENAME)) return NO;

    return YES;
}

static BOOL VerifySelfAndCompanion(void) {
    NSString *selfPath = FindFrameworkImage(@"AppSupportKit", @"AppSupportKit");
    NSString *otherPath = FindFrameworkImage(@"UIRuntime", @"UIRuntime");

    if (!FrameworkBundleIsValid(selfPath,
                                @"com.appipairaq.guard.AppSupportKit",
                                @"AppSupportKit")) return NO;

    if (!FrameworkBundleIsValid(otherPath,
                                @"com.appipairaq.guard.UIRuntime",
                                @"UIRuntime")) return NO;

    if (!SymbolMatches("AppSupportKitIdentity", EXPECTED_SELF_TOKEN)) return NO;
    if (!SymbolMatches("UIRuntimeIdentity", EXPECTED_OTHER_TOKEN)) return NO;

    return YES;
}

static BOOL VerifyEverything(void) {
    return VerifyAppIpaIraqCore() && VerifySelfAndCompanion();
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
