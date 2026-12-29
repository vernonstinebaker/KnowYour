WORKSPACE := KnowYourTeam.xcworkspace
IOS_SIM ?= iPhone 17 Pro Max

.PHONY: lint format check test test-core test-team test-ios test-ui dead-code build-mac build-ios-sim

lint:
	swiftlint --strict
	swiftformat --lint KnowYourCore/KnowYourCore KnowYourCore/KnowYourCoreTests KnowYourTeam/KnowYourTeam KnowYourTeam/KnowYourTeamTests

format:
	swiftformat KnowYourCore/KnowYourCore KnowYourCore/KnowYourCoreTests KnowYourTeam/KnowYourTeam KnowYourTeam/KnowYourTeamTests

check: lint build-mac build-ios-sim

build-mac:
	xcodebuild build -workspace $(WORKSPACE) -scheme KnowYourTeam -destination 'platform=macOS' -quiet

build-ios-sim:
	xcodebuild build -workspace $(WORKSPACE) -scheme KnowYourTeam -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO -quiet

test-core:
	xcodebuild test -workspace $(WORKSPACE) -scheme KnowYourCore -destination 'platform=macOS'

test-team:
	xcodebuild test -workspace $(WORKSPACE) -scheme KnowYourTeam -destination 'platform=macOS' -skip-testing:KnowYourTeamUITests

test-ios:
	xcodebuild test -workspace $(WORKSPACE) -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=$(IOS_SIM)' -skip-testing:KnowYourTeamUITests

test-ui:
	xcodebuild test -workspace $(WORKSPACE) -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=$(IOS_SIM)' -only-testing:KnowYourTeamUITests

test: test-core test-team

dead-code:
	@command -v periphery >/dev/null 2>&1 || { echo "periphery not installed"; exit 1; }
	periphery scan --workspace $(WORKSPACE) --schemes KnowYourCore KnowYourTeam --targets KnowYourCore KnowYourTeam --retain-public
