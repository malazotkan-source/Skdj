export TARGET = iphone:clang:latest:14.0
export ARCHS = arm64 arm64e
export DEBUG = 0
export FINALPACKAGE = 1
export PACKAGE_VERSION = 1.0.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Y7KRD
Y7KRD_FILES = Tweak.xm Y7Menu.m Y7Config.m Y7IL2CPP.m Y7Guard.m Y7Bridge.m
Y7KRD_CFLAGS = -fobjc-arc -O2 -I$(THEOS_PROJECT_DIR)/Headers
Y7KRD_LIBRARIES = substrate
Y7KRD_FRAMEWORKS = UIKit Foundation CoreGraphics QuartzCore AVFoundation

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 \"8 Ball Pool\" || true"
