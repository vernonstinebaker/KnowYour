# Progress Log — KnowYour Modernization

## 2026-12-29 — Phase 0: Preflight & Baseline

- **Branch alignment:** Fast-forwarded `main` from `7b757f2` to `f362bcd` (`integrate/fix-navigation-stack`, merging `origin/main` and `fix/navigation-stack-nesting`), preserving fleet prep blocks in `AGENTS.md` and `PLAN.md`.
- **Environment verified:**
  - Local build host: Xcode 27.3 (`27C47`), `swiftformat 0.64.8`, `swiftlint`, `gt 2.1.0`, `gh 2.108.0`, `xcodeproj` & `xcprojformatter` available at `/Applications/Xcode.app/Contents/Developer/usr/bin/`, 438 GiB free.
  - Remote desktop UI/Simulator host: Xcode 27.0 (`27A266a`), iOS 26.5 simulators (`iPhone 17 Pro Max`, `iPad Pro 13-inch (M5)` available), 312 GiB free.
  - Signing: `Config/Signing.xcconfig`, `Config/Local.xcconfig.example`, and gitignored symlink `Config/Local.xcconfig` are in place; `~/Config/Local.xcconfig` exists. No `DEVELOPMENT_TEAM` committed in either `project.xcproj`.
  - Remotes & mirror: `origin` (Gitea `vds/KnowYour`) and `github` (`vernonstinebaker/KnowYour`); push mirror configured (`sync_on_commit: true`, `interval: 8h0m0s`, `last_error: ""`).
- **Skills loaded:** `swiftui-specialist`, `swiftui-whats-new-27`, `llmchat-mac-settings-ui`, `modernize-tests`, `device-interaction`, `audit-xcode-security-settings`.
- **Baseline build/test results:**
  - `KnowYourCore` tests (macOS): failed 1 test (`MemoryLeakTests.testModelContainerDeallocation()`); compiler warnings including `#ActorIsolatedCall` (`TeamService.swift:481`), `#UnnecessaryEffectMarker`, `#VariableNeverMutated`, `#NoUsage`, always-true `!= nil`.
  - `KnowYourTeam` (macOS, signed): failed provisioning because `KnowYourTeam.entitlements` requests unused `aps-environment` + `com.apple.developer.aps-environment` (wildcard profile rejects it).
  - `KnowYourTeam` (macOS & iOS Simulator, `CODE_SIGNING_ALLOWED=NO`): `BUILD SUCCEEDED` with warnings (`TeamService.swift:481`, `ContentView.swift:56` `#NoUseUnstructuredThrowingTask`).
  - `swiftlint --strict --config swiftlint.yml`: 58 violations in 154 files.
- **Known gaps verified:**
  - No `Inject Git Version` build phase; `SettingsView.swift` hardcodes `"1.0.0"`.
  - 9 `ObservableObject` / Combine types (5 in `KnowYourCore`, 4 in `KnowYourTeam`).
  - 6 non-UI `XCTest` files (`RelationshipOrderingTests`, `ActivityTests`, `TeamAnalyticsTests`, `TeamServiceMembershipTests`, `StylesTests`, `CrossPlatformConsistencyTests`).
  - Missing `.swiftlint.yml`, `.swiftformat`, `Makefile`; legacy `swiftlint.yml` uses `strict: false`.
  - `SWIFT_VERSION` is `"5.0"` on all 6 targets.
  - `KnowYourTeam/KnowYourTeam/Assets.xcassets/AppIcon.appiconset` has no image assets (needs custom app icon + `docs/assets/AppIcon-1024.png`).
  - Existing bugs logged in `ISSUES.md`.

## 2026-12-29 — Phases 1 & 2: Tooling, Signing, Versioning, App Icon, Swift 6, `@Observable`, Swift Testing

- **Tooling & signing:**
  - Emptied unused push keys from `KnowYourTeam/KnowYourTeam/KnowYourTeam.entitlements`.
  - Added `Scripts/inject-git-version.sh`, wired conditional `Inject Git Version` phase into `KnowYourTeam.xcodeproj` via `xcodeproj` CLI + `xcprojformatter --update` (`CURRENT_PROJECT_VERSION=0`, `MARKETING_VERSION=0.0.0`, `ENABLE_USER_SCRIPT_SANDBOXING=NO`, `CLANG_WARN_IMPLICIT_FALLTHROUGH=YES`).
  - Added `.swiftlint.yml` (strict), scoped `Tests/.swiftlint.yml`, `.swiftformat` (`--swiftversion 6.0 --disable modifierOrder`), and `Makefile` (`lint`, `format`, `check`, `build-mac`, `build-ios-sim`, `test-core`, `test-team`, `test-ios`, `test-ui`, `test`, `dead-code`).
  - Populated `AppIcon.appiconset` (Light/Dark/Tinted 1024 + macOS sizes) and `docs/assets/AppIcon-1024.png` via CoreGraphics generator.
- **Swift 6, `@MainActor @Observable`, Swift Testing & bug fixes:**
  - Migrated all 6 targets to `SWIFT_VERSION = 6.0`, set `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` on `KnowYourCoreTests` and `KnowYourTeamTests` (kept unset on UI test targets).
  - Migrated all 9 `ObservableObject`/Combine types (5 in `KnowYourCore`, 4 in `KnowYourTeam`) to `@MainActor @Observable`. Zero remaining `ObservableObject`, `@Published`, `@StateObject`, `@ObservedObject`, `@EnvironmentObject`, or `import Combine`.
  - Stabilized `@Entry var profileImageSelector` default via `MockProfileImageSelector.sharedDefault` and updated `ProfileImageSelectorTests.swift`.
  - Added `AppVersionInfo` helper + tests, `SettingsUIComponents` + redesigned macOS Settings sidebar shell (`Display`, `Notifications`, `Quiet Hours`, `About`), single `QuietHoursEditorSheet`, and in-memory `-GoldenFixtures` seeder.
  - Migrated all 6 non-UI XCTest files to Swift Testing, closed `PLAN.md` coverage gaps, fixed `DiscardChangesDialog` ID-based diff, fixed `SwiftDataPersistenceService.saveSettings` copying `notificationSettings`, fixed `MemoryLeakTests`, removed `NavigationView`, fixed observer leak, force-unwraps, contrast issues, and unused-code warnings in `KnowYourCoreTests`.
  - Guarded `KnowYourTeamApp` and `ContentView` with `XCTestConfigurationFilePath`/`XCTestBundlePath` detection so macOS test host uses in-memory storage and skips notification permission prompts.
- **Verification:**
  - `make lint`: `0 violations, 0 serious in 135 files`; `0/135 files require formatting`.
  - `KnowYourCoreTests` (macOS): `360 tests in 59 suites passed after 1.139 seconds`, **0 warnings**.
  - `KnowYourTeamTests` (macOS): **83 tests passed**, **0 warnings** in `KnowYourTeam` and `KnowYourTeamTests`.
  - **Mutation checks (all 3 caught, then restored green):**
    1. `AppVersionInfo.formatted` (dropped `gitCommit`) → caught by `AppVersionInfoTests` (3 issues).
    2. `DiscardChangesDialog.modifiedRelationshipCount` (forced `0`) → caught by `StylesTests.discardChangesDialogDetectsModifiedExistingDrafts` (2 issues).
    3. `SwiftDataPersistenceService.saveSettings` (dropped `existing.notificationSettings = ...`) → initially missed due to shared SwiftData reference identity; added `swiftDataSaveSettingsCopiesNotificationSettingsFromDetachedInstance()` and confirmed caught (3 issues).
