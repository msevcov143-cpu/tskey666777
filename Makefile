TARGET = iphone:clang:latest:14.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = TrueSkate

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = TrueSkateAuth
TrueSkateAuth_FILES = Tweak.xm
TrueSkateAuth_CFLAGS = -fobjc-arc

include $(THEOS)/makefiles/tweak.mk
