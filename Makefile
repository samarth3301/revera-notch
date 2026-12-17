BUILD = build
XCODEBUILD = xcodebuild -project Revera.xcodeproj -scheme Revera -derivedDataPath $(BUILD) -quiet
APP = $(BUILD)/Build/Products/Release/Revera.app

.PHONY: build test install clean

build:
	$(XCODEBUILD) -configuration Release build

test:
	$(XCODEBUILD) test

install: build
	-pkill -x Revera
	rm -rf /Applications/Revera.app
	cp -R $(APP) /Applications/
	open /Applications/Revera.app

clean:
	rm -rf $(BUILD)
