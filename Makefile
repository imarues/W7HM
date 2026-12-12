THEOS_DEVICE_IP = 0
ARCHS = arm64
TARGET = iphone:clang:16.5:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SideloadUiFix UIRuntime AppSupportKit

SideloadUiFix_FILES = Tweak.x
SideloadUiFix_FRAMEWORKS = UIKit Foundation AVFoundation

UIRuntime_FILES = UIRuntime.x
UIRuntime_FRAMEWORKS = Foundation UIKit

AppSupportKit_FILES = AppSupportKit.x
AppSupportKit_FRAMEWORKS = Foundation UIKit

include $(THEOS)/makefiles/tweak.mk
