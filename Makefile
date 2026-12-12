THEOS_DEVICE_IP = 0
ARCHS = arm64
TARGET = iphone:clang:16.5:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SideloadUiFix

SideloadUiFix_FILES = Tweak.x
SideloadUiFix_FRAMEWORKS = UIKit Foundation AVFoundation



include $(THEOS)/makefiles/tweak.mk
