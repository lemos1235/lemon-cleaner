# 常用：make（查看帮助）、make run、make dmg
# 可覆盖变量：make build CONFIG=Debug BUILD_DIR=/tmp/lemon

CONFIG    ?= Release
BUILD_DIR ?= build

# 版本号来自最近的 v* tag，build number 随提交数递增（1006 用于接上旧版本号）
VERSION      ?= $(or $(shell git describe --tags --match 'v*' --abbrev=0 2>/dev/null | sed 's/^v//'),0.0.0)
BUILD_NUMBER ?= $(shell echo $$((1006 + $$(git rev-list --count HEAD))))

WORKSPACE := Lemon.xcworkspace
SCHEME    := Lemon
APP        = $(BUILD_DIR)/Build/Products/$(CONFIG)/Tencent Lemon.app
LOG        = $(BUILD_DIR)/xcodebuild-$(CONFIG).log

.DEFAULT_GOAL := help
.PHONY: help build debug run install dmg verify pods check-pods clean

help: ## Show all commands
	@awk -F ':.*## ' '/^[a-z-]+:.*## / { printf "  make %-11s %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

build: check-pods ## Build the app (Release by default)
	@mkdir -p "$(BUILD_DIR)"
	@echo "Building $(CONFIG) $(VERSION) ($(BUILD_NUMBER)), full log: $(LOG)"
	@xcodebuild build \
		-workspace $(WORKSPACE) \
		-scheme $(SCHEME) \
		-configuration $(CONFIG) \
		-destination 'generic/platform=macOS' \
		-derivedDataPath "$(BUILD_DIR)" \
		MARKETING_VERSION="$(VERSION)" \
		CURRENT_PROJECT_VERSION="$(BUILD_NUMBER)" \
		> "$(LOG)" 2>&1 \
	|| { grep -E 'error: |Undefined symbols' "$(LOG)" | sort -u; tail -n 20 "$(LOG)"; exit 1; }
	@echo "Built: $(APP) ($$(du -sh "$(APP)" | cut -f1 | tr -d ' '))"

debug: ## Build the Debug version
	@$(MAKE) --no-print-directory build CONFIG=Debug

run: debug ## Build and launch Debug (no helper install, no password)
	@open -n "$(BUILD_DIR)/Build/Products/Debug/Tencent Lemon.app"

install: ## Build and launch Release, which installs itself to /Applications (admin password required)
	@$(MAKE) --no-print-directory verify CONFIG=Release
	@open -n "$(BUILD_DIR)/Build/Products/Release/Tencent Lemon.app"

dmg: verify ## Package as build/Lemon-<version>.dmg
	@set -e; \
	version=$$(plutil -extract CFBundleShortVersionString raw "$(APP)/Contents/Info.plist"); \
	dmg="$(BUILD_DIR)/Lemon-$$version$(if $(filter Release,$(CONFIG)),,-$(CONFIG)).dmg"; \
	stage="$(BUILD_DIR)/dmg"; \
	rm -rf "$$stage"; mkdir -p "$$stage"; \
	ditto "$(APP)" "$$stage/Tencent Lemon.app"; \
	ln -s /Applications "$$stage/Applications"; \
	hdiutil create -quiet -ov -volname "Tencent Lemon" -srcfolder "$$stage" -format ULFO "$$dmg"; \
	rm -rf "$$stage"; \
	echo "Packaged: $$dmg ($$(du -h "$$dmg" | cut -f1 | tr -d ' '))"

verify: build ## Build, then check signature and architecture
	@codesign --verify --deep --strict "$(APP)"
	@test "$$(lipo -archs "$(APP)/Contents/MacOS/Tencent Lemon")" = arm64
	@echo "Signature and architecture OK"

pods: ## Run pod install (after changing Podfile or adding/removing localPod files)
	pod install

check-pods:
	@diff Podfile.lock Pods/Manifest.lock > /dev/null \
	|| { echo "Pods are out of sync with Podfile.lock, run make pods first"; exit 1; }

clean: ## Remove the default build directory
	rm -rf build
