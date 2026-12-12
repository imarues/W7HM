#include "IntegrityGuard.h"

__attribute__((visibility("default"))) const char *UIRuntimeIdentity(void) {
    return "com.appipairaq.guard.UIRuntime.v1.6A3F0C91";
}

__attribute__((constructor))
static void UIRuntimeInitialize(void) {
    AppIraqStartGuard();
}
