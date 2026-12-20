PROJECT := AndroidScreenshotsTransfer.xcodeproj
SCHEME  := AndroidScreenshotsTransfer
SOURCES := AndroidScreenshotsTransfer
APP     := Android Screenshots Transfer.app
DEST    ?= build
# xcodebuild が作る .app
BUILT   := build/Build/Products/Release/$(APP)
# make install の入れ先
INSTALLED_APP := /Applications/$(APP)
# プロセス名（実行ファイル名）
PROCESS := Android Screenshots Transfer

.DEFAULT_GOAL := help
.PHONY: help compile build install quit lint format

help: ## コマンドの一覧を表示する
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-8s %s\n", $$1, $$2}'

# Release ビルドだけを行う（build と install の共通部分。一覧には出さない）
compile:
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -configuration Release \
	  -derivedDataPath build build >/dev/null

build: compile ## Release ビルドして .app を DEST（既定は build/）に取り出す
	mkdir -p "$(DEST)"
	rm -rf "$(DEST)/$(APP)"
	cp -R "$(BUILT)" "$(DEST)/"
	open -R "$(DEST)/$(APP)"

install: compile quit ## Release ビルドして /Applications に入れ、起動する
	rm -rf "$(INSTALLED_APP)"
	ditto "$(BUILT)" "$(INSTALLED_APP)"
	open "$(INSTALLED_APP)"
	@echo "✓ Installed $(INSTALLED_APP)"

# 起動中のアプリを通常の終了で閉じ、終わるまで最大 10 秒待つ。
# 起動したままだと置き換え後も古いほうが動き続けるため。Bundle ID はビルドしたアプリから読む
quit: ## 起動中のアプリを終了する
	@if pgrep -x "$(PROCESS)" > /dev/null; then \
		osascript -e "tell application id \"$$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$(BUILT)/Contents/Info.plist")\" to quit"; \
		for i in $$(seq 50); do pgrep -x "$(PROCESS)" > /dev/null || break; sleep 0.2; done; \
		if pgrep -x "$(PROCESS)" > /dev/null; then echo "$(PROCESS) did not quit; quit it and try again" >&2; exit 1; fi; \
	fi

lint: ## swift-format でチェックする（違反があれば失敗）
	@xcrun swift-format lint --strict --parallel --recursive $(SOURCES)
	@echo "✓ No issues"

format: ## swift-format で整形する
	@xcrun swift-format format --in-place --parallel --recursive $(SOURCES)
	@echo "✓ Formatted"
