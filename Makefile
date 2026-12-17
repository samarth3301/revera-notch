MAC = apps/mac
WEB = apps/web
XCODEBUILD = xcodebuild -project $(MAC)/Revera.xcodeproj -scheme Revera -derivedDataPath $(MAC)/build -quiet
APP = $(MAC)/build/Build/Products/Release/Revera.app

.DEFAULT_GOAL := help
.PHONY: help build test install web web-check clean

help: ## List the commands
	@grep -E '^[a-z-]+:.*##' $(MAKEFILE_LIST) | awk -F ':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

build: ## Build the app in Release
	$(XCODEBUILD) -configuration Release build

test: ## Run the app's tests
	$(XCODEBUILD) test

install: build ## Build the app and put it in Applications
	-pkill -x Revera
	rm -rf /Applications/Revera.app
	cp -R $(APP) /Applications/
	open /Applications/Revera.app

web: ## Run the website at localhost:3000
	cd $(WEB) && pnpm install && pnpm dev

web-check: ## Lint, build and type-check the website
	cd $(WEB) && pnpm install --frozen-lockfile && pnpm lint && pnpm build && pnpm typecheck

clean: ## Delete build output
	rm -rf $(MAC)/build $(WEB)/.next
