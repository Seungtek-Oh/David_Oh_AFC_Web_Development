.PHONY: help project open build clean secrets

SCHEME  := Glance
DEST    := 'platform=iOS Simulator,name=iPhone 15 Pro'

help:
	@echo "make secrets   Create Config/Secrets.xcconfig from the example"
	@echo "make project   Generate Glance.xcodeproj with XcodeGen"
	@echo "make open      Generate the project and open it in Xcode"
	@echo "make build     Build the app for the iOS Simulator"
	@echo "make clean     Remove the generated project and build output"

secrets:
	@if [ -f Config/Secrets.xcconfig ]; then \
		echo "Config/Secrets.xcconfig already exists — leaving it alone."; \
	else \
		cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig; \
		echo "Created Config/Secrets.xcconfig — fill in your client IDs."; \
	fi

project:
	@command -v xcodegen >/dev/null 2>&1 || { \
		echo "XcodeGen is not installed. Run: brew install xcodegen"; exit 1; }
	xcodegen generate

open: project
	open Glance.xcodeproj

build: project
	xcodebuild -project Glance.xcodeproj -scheme $(SCHEME) -destination $(DEST) build

clean:
	rm -rf Glance.xcodeproj build
