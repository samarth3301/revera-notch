BUILD = build
XCODEBUILD = xcodebuild -project Brim.xcodeproj -scheme Brim -derivedDataPath $(BUILD) -quiet
APP = $(BUILD)/Build/Products/Release/Brim.app

.PHONY: build test install clean

build:
	$(XCODEBUILD) -configuration Release build

test:
	$(XCODEBUILD) test

install: build
	-pkill -x Brim
	rm -rf /Applications/Brim.app
	cp -R $(APP) /Applications/
	open /Applications/Brim.app

clean:
	rm -rf $(BUILD)
