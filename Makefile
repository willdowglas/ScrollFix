# ScrollFix build tasks. Run `make help` to list them.

APP_NAME      := ScrollFix
VERSION       ?= $(shell cat VERSION)
BUILD_NUMBER  ?= $(shell git rev-list --count HEAD 2>/dev/null || echo 1)
BUNDLE_ID     ?= dev.scrollfix.ScrollFix
SIGN_IDENTITY ?= -
ARCHS         ?= arm64 x86_64
INSTALL_DIR   ?= $(HOME)/Applications
# Name of a `xcrun notarytool store-credentials` keychain profile.
NOTARY_PROFILE ?=

DIST_DIR   := dist
APP        := $(DIST_DIR)/$(APP_NAME).app
DMG        := $(DIST_DIR)/$(APP_NAME)-$(VERSION).dmg
ZIP        := $(DIST_DIR)/$(APP_NAME)-$(VERSION).zip
ARCH_FLAGS := $(foreach arch,$(ARCHS),--arch $(arch))

# Some toolchains (seen with the Swift 6.4 Command Line Tools) intermittently
# drop the swift-testing macro plugin from test compiles; pointing at it
# explicitly makes `swift test` deterministic and is harmless elsewhere.
TESTING_PLUGINS := $(shell dirname "$$(dirname "$$(xcrun --find swift)")")/lib/swift/host/plugins/testing
TEST_FLAGS      := $(if $(wildcard $(TESTING_PLUGINS)),-Xswiftc -plugin-path -Xswiftc $(TESTING_PLUGINS))

export VERSION BUILD_NUMBER BUNDLE_ID SIGN_IDENTITY

.DEFAULT_GOAL := help

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*## "} /^[a-zA-Z_-]+:.*## / {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

.PHONY: build
build: ## Debug build of every target
	swift build

.PHONY: test
test: ## Run the unit tests
	swift test $(TEST_FLAGS)

.PHONY: lint
lint: ## Check formatting with swift-format
	swift format lint --strict --recursive Package.swift Sources Tests

.PHONY: format
format: ## Format the sources in place with swift-format
	swift format format --in-place --recursive Package.swift Sources Tests

.PHONY: icon
icon: ## Redraw App/AppIcon.icns and docs/images/icon.png from scripts/make-icon.swift
	swift scripts/make-icon.swift App/AppIcon.icns docs/images/icon.png

.PHONY: app
app: ## Build the release app bundle into dist/ (ARCHS="arm64 x86_64")
	swift build -c release $(ARCH_FLAGS) --product $(APP_NAME)
	@mkdir -p $(DIST_DIR)
	scripts/bundle-app.sh "$$(swift build -c release $(ARCH_FLAGS) --show-bin-path)/$(APP_NAME)" "$(APP)"

.PHONY: dmg
dmg: app ## Package the app into a drag-to-install disk image
	@rm -rf "$(DIST_DIR)/dmg" "$(DMG)"
	@mkdir -p "$(DIST_DIR)/dmg"
	ditto "$(APP)" "$(DIST_DIR)/dmg/$(APP_NAME).app"
	ln -s /Applications "$(DIST_DIR)/dmg/Applications"
	hdiutil create -quiet -volname "$(APP_NAME)" -srcfolder "$(DIST_DIR)/dmg" -ov -format UDZO "$(DMG)"
	@rm -rf "$(DIST_DIR)/dmg"
	@if [ "$(SIGN_IDENTITY)" != "-" ]; then codesign --force --timestamp --sign "$(SIGN_IDENTITY)" "$(DMG)"; fi
	@echo "Created $(DMG)"

.PHONY: zip
zip: app ## Package the app into a zip archive
	@rm -f "$(ZIP)"
	ditto -c -k --keepParent "$(APP)" "$(ZIP)"
	@echo "Created $(ZIP)"

.PHONY: notarize
notarize: ## Notarize and staple the DMG (needs SIGN_IDENTITY="Developer ID Application: ..." and NOTARY_PROFILE)
	@if [ "$(SIGN_IDENTITY)" = "-" ]; then echo "error: notarization needs a Developer ID SIGN_IDENTITY" >&2; exit 1; fi
	@if [ -z "$(NOTARY_PROFILE)" ]; then echo "error: set NOTARY_PROFILE (see xcrun notarytool store-credentials)" >&2; exit 1; fi
	$(MAKE) dmg
	xcrun notarytool submit "$(DMG)" --keychain-profile "$(NOTARY_PROFILE)" --wait
	xcrun stapler staple "$(DMG)"

.PHONY: run
run: app ## Build the app bundle and launch it from dist/
	open "$(APP)"

.PHONY: install
install: app ## Install into INSTALL_DIR (default ~/Applications), replacing a running copy
	@pkill -x $(APP_NAME) 2>/dev/null && sleep 1 || true
	@mkdir -p "$(INSTALL_DIR)"
	rm -rf "$(INSTALL_DIR)/$(APP_NAME).app"
	ditto "$(APP)" "$(INSTALL_DIR)/$(APP_NAME).app"
	open "$(INSTALL_DIR)/$(APP_NAME).app"

.PHONY: uninstall
uninstall: ## Quit and remove the installed app
	@pkill -x $(APP_NAME) 2>/dev/null || true
	rm -rf "$(INSTALL_DIR)/$(APP_NAME).app"

.PHONY: reset-permissions
reset-permissions: ## Forget the Accessibility grant (needed after re-signing ad hoc)
	tccutil reset Accessibility $(BUNDLE_ID)

.PHONY: clean
clean: ## Remove build products
	rm -rf .build $(DIST_DIR)
