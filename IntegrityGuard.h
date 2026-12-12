#pragma once
#import <UIKit/UIKit.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#include <string.h>
#include <stdlib.h>

typedef const char *(*AppIraqIdentityFn)(void);

static BOOL AppIraqIsMainApplication(void) {
    return [[NSBundle mainBundle].bundlePath.pathExtension isEqualToString:@"app"];
}
static NSString *AppIraqLoadedImage(NSString *filename) {
    NSString *bundle = [[NSBundle mainBundle].bundlePath stringByResolvingSymlinksInPath];
    NSString *prefix = [bundle stringByAppendingString:@"/"];
    uint32_t count = _dyld_image_count();
    for (uint32_t i=0; i<count; ++i) {
        const char *raw = _dyld_get_image_name(i);
        if (!raw) continue;
        NSString *path = [NSString stringWithUTF8String:raw];
        if ([[path lastPathComponent] isEqualToString:filename] &&
            [[path stringByResolvingSymlinksInPath] hasPrefix:prefix]) return path;
    }
    return nil;
}
static BOOL AppIraqIdentityMatches(NSString *path, const char *symbol, const char *expected) {
    if (!path) return NO;
    void *handle = dlopen(path.fileSystemRepresentation, RTLD_LAZY | RTLD_NOLOAD);
    void *addr = dlsym(handle ? handle : RTLD_DEFAULT, symbol);
    Dl_info info = {0};
    BOOL ok = NO;
    if (addr && dladdr(addr, &info) && info.dli_fname) {
        NSString *actual = [[NSString stringWithUTF8String:info.dli_fname] stringByResolvingSymlinksInPath];
        if ([actual isEqualToString:[path stringByResolvingSymlinksInPath]]) {
            const char *value = ((AppIraqIdentityFn)addr)();
            ok = value && strcmp(value, expected)==0;
        }
    }
    if (handle) dlclose(handle);
    return ok;
}
static NSString *AppIraqIntegrityFailure(void) {
    NSString *core = AppIraqLoadedImage(@"SideloadUiFix.dylib");
    NSString *ui = AppIraqLoadedImage(@"UIRuntime.dylib");
    NSString *support = AppIraqLoadedImage(@"AppSupportKit.dylib");
    if (!core) return @"SideloadUiFix.dylib is missing or not loaded.";
    if (!ui) return @"UIRuntime.dylib is missing or not loaded.";
    if (!support) return @"AppSupportKit.dylib is missing or not loaded.";
    if (!AppIraqIdentityMatches(ui, "UIRuntimeIdentity", "com.appipairaq.guard.UIRuntime.v1.6A3F0C91")) return @"UIRuntime identity mismatch.";
    if (!AppIraqIdentityMatches(support, "AppSupportKitIdentity", "com.appipairaq.guard.AppSupportKit.v1.C84E217B")) return @"AppSupportKit identity mismatch.";
    if (!AppIraqIdentityMatches(core, "AppIpaIraqIdentity", "com.appipairaq.core.v1.9B2D4E61")) return @"Core identity mismatch.";
    if (!AppIraqIdentityMatches(core, "AppIpaIraqTelegramURL", "https://t.me/ipappiraq") ||
        !AppIraqIdentityMatches(core, "AppIpaIraqLibraryURL", "https://t.me/ipappiraq") ||
        !AppIraqIdentityMatches(core, "AppIpaIraqHelpURL", "https://t.me/vipmahd")) return @"Protected link mismatch.";
    if (!AppIraqIdentityMatches(core, "AppIpaIraqVideoSHA256", "15d2fe586a8d96d721707ccd11052c73ff8bbf1df95e4bed31267048ac1818a8") ||
        !AppIraqIdentityMatches(core, "AppIpaIraqPosterSHA256", "87dce86004bf5bacec71b712cc4f615eb1d6169ca817f9497cbaf2ea645a5f8b") ||
        !AppIraqIdentityMatches(core, "AppIpaIraqVideoFilename", "appipairaq.mp4") ||
        !AppIraqIdentityMatches(core, "AppIpaIraqPosterFilename", "appipairaqPoster.jpg")) return @"Protected media mismatch.";
    return nil;
}
static UIWindow *AppIraqActiveWindow(void) {
    UIApplication *app = UIApplication.sharedApplication;
    for (UIScene *scene in app.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class] || scene.activationState != UISceneActivationStateForegroundActive) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow && !w.hidden) return w;
    }
    for (UIWindow *w in app.windows) if (w.isKeyWindow && !w.hidden) return w;
    return nil;
}
static BOOL AppIraqShowIntegrityWarning(NSString *reason) {
    UIApplication *app = UIApplication.sharedApplication;
    const void *key = (const void *)sel_registerName("appipairaq_integrity_warning_v5");
    if (objc_getAssociatedObject(app,key)) return YES;
    UIWindow *window = AppIraqActiveWindow();
    if (!window || app.applicationState != UIApplicationStateActive) return NO;
    objc_setAssociatedObject(app,key,@YES,OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    UIView *overlay = [[[UIView alloc] initWithFrame:window.bounds] autorelease];
    overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    overlay.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.97];
    UILabel *message = [[[UILabel alloc] initWithFrame:CGRectInset(overlay.bounds,24,30)] autorelease];
    message.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    message.textAlignment = NSTextAlignmentCenter;
    message.numberOfLines = 0;
    message.textColor = [UIColor colorWithRed:1 green:0.25 blue:0.25 alpha:1];
    message.font = [UIFont systemFontOfSize:19 weight:UIFontWeightSemibold];
    message.text = [NSString stringWithFormat:@"تحذير: تعذر التحقق من سلامة الملفات\n\nIntegrity verification failed\n\n%@\n\nappipairaq", reason];
    [overlay addSubview:message];
    [window addSubview:overlay];
    [window bringSubviewToFront:overlay];
    NSLog(@"[appipairaq] Integrity failure: %@",reason);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4.0*NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ abort(); });
    return YES;
}
static void AppIraqGuardTick(void) {
    static NSUInteger failures = 0;
    @autoreleasepool {
        if (!AppIraqIsMainApplication()) return;
        NSString *reason = AppIraqIntegrityFailure();
        if (reason) {
            failures++;
            if (failures >= 3 && AppIraqShowIntegrityWarning(reason)) return;
        } else failures = 0;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.25*NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AppIraqGuardTick(); });
    }
}
static void AppIraqStartGuard(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5.0*NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ AppIraqGuardTick(); });
}
