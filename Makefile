PROJECT := AndroidScreenshotsTransfer.xcodeproj
SCHEME  := AndroidScreenshotsTransfer
SOURCES := AndroidScreenshotsTransfer
APP     := Android Screenshots Transfer.app
DEST    ?= build

.DEFAULT_GOAL := help
.PHONY: help build lint format

help: ## コマンドの一覧を表示する
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-8s %s\n", $$1, $$2}'

build: ## Release ビルドして .app を DEST（既定は build/）に取り出す
	xcodebuild -project $(PROJECT) -scheme $(SCHEME) -configuration Release \
	  -derivedDataPath build build >/dev/null
	mkdir -p "$(DEST)"
	rm -rf "$(DEST)/$(APP)"
	cp -R "build/Build/Products/Release/$(APP)" "$(DEST)/"
	open -R "$(DEST)/$(APP)"

lint: ## swift-format でチェックする（違反があれば失敗）
	@xcrun swift-format lint --strict --parallel --recursive $(SOURCES)
	@echo "✓ No issues"

format: ## swift-format で整形する
	@xcrun swift-format format --in-place --parallel --recursive $(SOURCES)
	@echo "✓ Formatted"
