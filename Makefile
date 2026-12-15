APP := build/Pomobar.app

.PHONY: test build app run clean

test:
	swift test

build:
	swift build -c release

app: build
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS
	cp "$$(swift build -c release --show-bin-path)/Pomobar" $(APP)/Contents/MacOS/Pomobar
	cp Resources/Info.plist $(APP)/Contents/Info.plist
	codesign -s - --force $(APP)

run: app
	open $(APP)

clean:
	rm -rf .build build
