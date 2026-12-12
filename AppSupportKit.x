#include "IntegrityGuard.h"

__attribute__((visibility("default"))) const char *AppSupportKitIdentity(void) {
    return "com.appipairaq.guard.AppSupportKit.v1.C84E217B";
}

__attribute__((constructor))
static void AppSupportKitInitialize(void) {
    AppIraqStartGuard();
}
