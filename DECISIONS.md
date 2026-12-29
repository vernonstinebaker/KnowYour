# Architecture & Modernization Decisions — KnowYour

## D1 — Branch integration onto `main` (2026-12-29)
- **Decision:** Fast-forward `main` to `integrate/fix-navigation-stack` (`f362bcd`) before beginning modernization work, keeping the fleet prep additions in `AGENTS.md` and `PLAN.md`.
- **Rationale:** `integrate/fix-navigation-stack` already cleanly merges `origin/main` (`7b757f2`) and `fix/navigation-stack-nesting` (`34a4254`), preserving the JSON `project.xcproj` migration, `Local.xcconfig` signing setup, MIT `LICENSE`, and navigation-stack fix. Doing modernization on `main` keeps source-of-truth publishing simple.

## D2 — Remove unused remote-push entitlements (2026-12-29)
- **Decision:** Remove `aps-environment` and `com.apple.developer.aps-environment` from `KnowYourTeam/KnowYourTeam/KnowYourTeam.entitlements`.
- **Rationale:** The codebase uses only local `UNUserNotificationCenter` notifications (zero `registerForRemoteNotifications`, `PushKit`, or `CloudKit` references). Retaining unused push entitlements breaks macOS signing with wildcard development profiles.

## D3 — Custom App Icon generation (2026-12-29)
- **Decision:** Generate and populate a custom AppIcon in `KnowYourTeam/KnowYourTeam/Assets.xcassets/AppIcon.appiconset/` and save `docs/assets/AppIcon-1024.png`.
- **Rationale:** `AppIcon.appiconset/Contents.json` currently references zero image files (placeholder only). Fleet rules require creating a custom icon when missing.

## D4 — Retain XCUIAutomation UI tests as XCTest (2026-12-29)
- **Decision:** Migrate all 6 non-UI unit/integration test files to Swift Testing (`@Suite`, `@Test`, `#expect`), while keeping `KnowYourTeamUITests` as XCTest.
- **Rationale:** Per Apple's `modernize-tests` guidance, XCUIAutomation tests cannot use Swift Testing.

## D5 — Strict Swift 6 concurrency & `@MainActor @Observable` (2026-12-29)
- **Decision:** Upgrade all targets to `SWIFT_VERSION = 6.0`, remove `ObservableObject`/`Combine` from the 9 service/coordinator classes in favor of `@MainActor @Observable` (and SwiftUI `@Environment(Type.self)` / `@Bindable` / `@State`), and replace `Combine` debouncing in `ReminderService` with a lightweight cancellable `Task` debounce triggered explicitly via settings mutations / observer callback (no Combine dependency).
- **Rationale:** Matches fleet standards (`LLMChat`, `llmserverplus`, `Stationhouse`), eliminates actor-isolation warnings, and removes unnecessary Combine coupling.

## D6 — Fleet versioning via conditional script + `AppVersionInfo` helper (2026-12-29)
- **Decision:** Add `Scripts/inject-git-version.sh` and wire an `Inject Git Version` script build phase on `KnowYourTeam` (writing `CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, `GitCommit` = short hash only when changed). Display all three in Settings/About as `YYYY.M.D (YYYYMMDDNN, hash)` via a shared helper in `KnowYourCore` or `KnowYourTeam`.
- **Rationale:** Follows `fleet-docs/docs/app-versioning.md` and preserves the incremental CodeSign seal.

## D7 — macOS Settings redesign per `llmchat-mac-settings-ui` (2026-12-29)
- **Decision:** Build shared `SettingsUIComponents` and adopt the sidebar + `SettingsHeader` + glass-surface shell on macOS Settings (Display, Notifications, Quiet Hours, Data, About), with a labeled **Add** button, single Add/Edit dialog, and visible pencil/trash actions for Quiet Hours ranges. Keep an idiomatic iOS/iPadOS Settings form sharing the same logic and About version readout.
- **Rationale:** Aligns macOS Settings with `LLMChat`/`LLMServerPlus` design system while keeping iOS native.

## D8 — Synthetic golden fixtures for screenshots & testing (2026-12-29)
- **Decision:** Add a launch flag (`-GoldenFixtures`) that seeds realistic, completely fictional team/people/activity/relationship/employment data in an **in-memory** SwiftData container (with clean synthetic initials/vector avatars generated programmatically rather than stock headshots) for UI verification and portfolio screenshots.
- **Rationale:** Guarantees reproducible, privacy-safe screenshots without touching real user data or relying on external photos.

## D9 — Lint, format, and project-file tooling (2026-12-29)
- **Decision:** Replace `swiftlint.yml` (`strict: false`) and `KnowYourTeam/swiftlint.yml` with root `.swiftlint.yml` (`strict: true`), `.swiftformat` (matching `LLMChat`/`llmserverplus`), and `Makefile` (`lint`, `format`, `check`, `test`, `test-ios`, `dead-code`). Keep `project.xcproj` edited via the `xcodeproj` CLI and canonicalized with `xcprojformatter --update`.
- **Rationale:** Matches sibling fleet repos and honors the rule against direct manual project-file edits.
