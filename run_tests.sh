#!/bin/bash
set -ex -o pipefail

ARTIFACTS_DIR="./build_artifacts"
rm -rf "$ARTIFACTS_DIR"
mkdir -p "$ARTIFACTS_DIR"

# Clean DerivedData to avoid conflicts
rm -rf ~/Library/Developer/Xcode/DerivedData/KnowYourTeam-*

echo "--- Running KnowYourCore unit tests (macOS) ---"
xcodebuild test \
  -workspace KnowYourTeam.xcworkspace \
  -scheme KnowYourCore \
  -destination 'platform=macOS' \
  -resultBundlePath "$ARTIFACTS_DIR/core-test-results.xcresult" \
  -enableCodeCoverage YES \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" \
  SWIFT_SIGNING_IDENTITY="" \
  | tee "$ARTIFACTS_DIR/core-test.log"

echo "--- Running KnowYourTeam UI tests (iOS Sim) ---"
xcodebuild test \
  -workspace KnowYourTeam.xcworkspace \
  -scheme KnowYourTeam \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0' \
  -only-testing:KnowYourTeamUITests/KnowYourTeamUITests \
  -resultBundlePath "$ARTIFACTS_DIR/ui-test-results.xcresult" \
  -enableCodeCoverage YES \
  CODE_SIGN_IDENTITY="" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  DEVELOPMENT_TEAM="" \
  PROVISIONING_PROFILE_SPECIFIER="" \
  SWIFT_SIGNING_IDENTITY="" \
  | tee "$ARTIFACTS_DIR/ui-test.log"

echo "--- Merging code coverage ---"
xcrun xccov merge \
  "$ARTIFACTS_DIR/core-test-results.xcresult" \
  "$ARTIFACTS_DIR/ui-test-results.xcresult" \
  --save-report "$ARTIFACTS_DIR/merged-coverage.xcresult"

xcrun xccov view --report --json "$ARTIFACTS_DIR/merged-coverage.xcresult" > "$ARTIFACTS_DIR/final-coverage.json"

echo "✅ Tests complete. Artifacts in $ARTIFACTS_DIR"
ls -la "$ARTIFACTS_DIR"