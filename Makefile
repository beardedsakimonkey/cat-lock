APP = build/Cat Lock.app
SWIFTC = xcrun swiftc -target $(shell uname -m)-apple-macos13.0
# Keep the app identity stable across local updates when a certificate is available.
SIGN_IDENTITY ?= $(shell security find-identity -v -p codesigning | awk '/"Apple Development:/ {print $$2; found=1; exit} END {if (!found) print "-"}')

.PHONY: build run test
build:
	mkdir -p "$(APP)/Contents/MacOS"
	cp Info.plist "$(APP)/Contents/"
	$(SWIFTC) -O Sources/*.swift -o "$(APP)/Contents/MacOS/CatLock"
	codesign --force --sign "$(SIGN_IDENTITY)" "$(APP)"

run: build
	open "$(APP)"

test:
	mkdir -p build
	$(SWIFTC) Sources/KeyboardLock.swift Tests/main.swift -o build/FilterTests
	build/FilterTests
