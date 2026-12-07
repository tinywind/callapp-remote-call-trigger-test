SHELL := bash

VERIFY_WORKERS ?= $(shell nproc 2>/dev/null | awk '{w=int($$1/2); if (w<1) w=1; print w}')
ifeq ($(strip $(VERIFY_WORKERS)),)
VERIFY_WORKERS := 4
endif

ANDROID_SDK_DIR ?= $(or $(ANDROID_HOME),$(ANDROID_SDK_ROOT),$(wildcard $(HOME)/Android/Sdk))
ANDROID_ENV := $(if $(ANDROID_SDK_DIR),ANDROID_HOME="$(ANDROID_SDK_DIR)",)

.PHONY: help verify-push verify-full verify

help:
	@printf '%s\n' \
	  'make verify-push  Fast push gate (FCM tool tests, desktop typecheck + unit tests, Android JVM unit tests)' \
	  'make verify-full  Full verification (FCM tool tests, desktop build + tests, Android assembleDebug + test + lint)' \
	  'make verify       Alias of verify-full'

verify-push:
	node --test --test-concurrency=$(VERIFY_WORKERS) tools/fcm-security.test.mjs
	VERIFY_WORKERS=$(VERIFY_WORKERS) npm --prefix desktop run verify:push
	cd android && $(ANDROID_ENV) ./gradlew --no-daemon --max-workers=$(VERIFY_WORKERS) testDebugUnitTest

verify-full:
	node --test --test-concurrency=$(VERIFY_WORKERS) tools/fcm-security.test.mjs
	VERIFY_WORKERS=$(VERIFY_WORKERS) npm --prefix desktop run verify:full
	cd android && $(ANDROID_ENV) ./gradlew --no-daemon --max-workers=$(VERIFY_WORKERS) assembleDebug test lint

verify: verify-full
