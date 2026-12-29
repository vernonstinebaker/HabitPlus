PROJECT := HabitPlus.xcodeproj
SCHEME := HabitPlus
IOS_DEST ?= generic/platform=iOS Simulator
SIM_DEST ?= platform=iOS Simulator,name=iPhone 17 Pro Max

.PHONY: lint format check build-release test test-ios test-ui dead-code

lint:
	swiftlint --strict
	swiftformat HabitPlus HabitPlusTests --lint

format:
	swiftformat HabitPlus HabitPlusTests

check:
	xcodebuild build -project $(PROJECT) -scheme $(SCHEME) -destination '$(IOS_DEST)' -quiet

build-release:
	xcodebuild build -project $(PROJECT) -scheme $(SCHEME) -configuration Release -destination '$(IOS_DEST)' CODE_SIGNING_ALLOWED=NO

test-ios:
	xcodebuild test -project $(PROJECT) -scheme $(SCHEME) -destination '$(SIM_DEST)' -skip-testing:HabitPlusUITests

test-ui:
	xcodebuild test -project $(PROJECT) -scheme $(SCHEME) -destination '$(SIM_DEST)' -only-testing:HabitPlusUITests

test: test-ios

dead-code:
	@if command -v periphery >/dev/null 2>&1; then \
		periphery scan --project $(PROJECT) --schemes $(SCHEME) --targets HabitPlus --strict; \
	else \
		echo "periphery not installed (brew install periphery)"; \
	fi
