# Issues & Audit Log — KnowYour

## Open / Discovered During Phase 0 & Code Audit

| ID | Severity | Area | Description | Status |
|---|---|---|---|---|
| I-01 | High | Signing | `KnowYourTeam.entitlements` declares unused `aps-environment` + `com.apple.developer.aps-environment`, breaking macOS signed build with wildcard profile. | Fixed (removed unused push keys) |
| I-02 | High | Tests | `MemoryLeakTests.testModelContainerDeallocation()` fails on macOS baseline run (`weakContainer` still non-nil at assertion time). | Fixed (`autoreleasepool` + yield; passes in 360-test suite) |
| I-03 | High | Crash | `TeamGridView.swift:212` force-unwraps `result.map { $0.first! }` inside `.fileImporter` handler. | Fixed (safe optional handling) |
| I-04 | High | Crash/Bug | `SettingsView.swift` `QuietHoursInlineEditor`: force-unwraps `draft.wrappedValue!`, uses `.alert(..., isPresented: .constant(...))`, and trash button clears only `newRangeDraft = nil` instead of closing `editingRangeDraft`. | Fixed (single `QuietHoursEditorSheet`, non-constant alert bindings) |
| I-05 | High | Bug | `PersonProfileView.swift:121-130` registers `NotificationCenter` observers on every `.onAppear` without removing them on `.onDisappear` (leak & duplicate calls). | Fixed (removed on `.onDisappear`) |
| I-06 | Medium | Concurrency | `TeamService.swift:481` calls `@MainActor` `handlePersonDeletion` from nonisolated `NotificationCenter` closure (`#ActorIsolatedCall` warning). | Fixed (`MainActor.assumeIsolated`) |
| I-07 | Medium | Concurrency | `ContentView.swift:56` creates unused unstructured throwing `Task` (`#NoUseUnstructuredThrowingTask` warning). | Fixed (`do/catch` with logging) |
| I-08 | Medium | Visual/A11y | `PersonView.swift:175` placeholder uses `.background(Color.secondary)` on a `RoundedRectangle` with secondary icon foreground (poor contrast); `rowContent` selection uses 0.7 opacity accent. | Fixed (gradient-initial placeholder, 0.18 selection opacity) |
| I-09 | Medium | Visual/A11y | `EmptyStateComponent.swift:314` `.card` style uses solid `Color.secondary` background behind primary/secondary text (poor readability). | Fixed (`.thinMaterial` + stroke) |
| I-10 | Medium | Visual/A11y | `TeamPillView.swift:93-102` inverts selected/unselected contrast; selected pill on macOS renders white text on light tint in Light Mode. | Fixed (contrast-safe pill styling) |
| I-11 | Medium | Logic/SwiftUI | `TeamCompositionHistoryView.swift` duplicates private `TeamAnalytics` instead of using `KnowYourCore.TeamAnalytics`, and `MembershipEvent.id = UUID()` regenerates on every read (unstable SwiftUI identity). | Fixed (uses `KnowYourCore.TeamAnalytics`, stable IDs, `.monospacedDigit()`) |
| I-12 | Medium | UI/A11y | `PersonProfileView.swift`: busted `enhancedHeroSection` nesting, inconsistent `statItem` font hierarchy, "Add Company" accessibilityIdentifier copy-paste bug (`profile.interests.add`), `.background(.ultraThinMaterial)` placeholder bug, inverted toolbar placements (`editButton` in `.cancellationAction`), hardcoded `800`/`400` widths, `#Preview` missing `settingsService`. | Fixed (to be visually verified in QA rounds) |
| I-13 | Medium | UI | `TeamManagementView.swift`: triple duplicate `.onAppear`/`.onChange`, `AnyView` usage, empty `.onChange` handler, saves on every keystroke, missing error feedback on failed member add, no `Add Team` / `Archived Teams` buttons on macOS split sidebar. | Fixed (to be visually verified in QA rounds) |
| I-14 | Medium | Logic | `Styles.swift:956/975/994` (`DiscardChangesDialog`) computes modified count as `nonNewNonDeleted.count - original.count`, which is always <= 0 and ignores actual field edits. | Fixed (ID-based draft diff; TDD + mutation check verified) |
| I-15 | Medium | Versioning | `SettingsView.swift:269` hardcodes `"1.0.0"`; no `Inject Git Version` build phase exists. | Fixed (`Scripts/inject-git-version.sh` + `AppVersionInfo.current.formatted`; mutation check verified) |
| I-16 | Medium | Deprecation | `ShareExportView.swift:41` uses deprecated `NavigationView` on iOS. | Fixed (`NavigationStack`) |
| I-17 | Medium | Tests | `ServiceErrorHandlingTests.swift:127-146` (`testDataExportServiceInvalidJSONImport`) defines `invalidJSON` without testing it. | Fixed |
| I-18 | Medium | Coverage | `PLAN.md` gaps: `Relationship` Codable tests, `TeamService` soft-delete/archive/restore/team(for:) tests, `SettingsService` mock persistence error tests. | Fixed (`RelationshipTests`, `TeamServiceTests`, `SettingsServiceTests`) |
| I-19 | Medium | Safety | Production `Relationship.swift:67` force-unwraps `customLabel!`; `TeamService.swift:175,467` force-unwraps re-fetched team; `EmptyStateComponent.swift:141,158` force-unwraps closure optionals; `TeamGridView.swift:212` force-unwraps `.first!`; previews use `as!`/`try!`. | Fixed (zero force-unwraps/casts/tries in production) |
| I-20 | Low | Styling/Lint | `swiftlint --strict` reports 58 violations; missing `.swiftformat` and `Makefile`. `KnowYourTeam/KnowYourTeam/Views/TeamGridView.swift` filter key watches `peopleCount` rather than name/title edits. | Fixed (`make lint` 0 violations / 0 formatting diffs; `peopleFingerprint`) |
| I-21 | Low | Asset | `KnowYourTeam/KnowYourTeam/Assets.xcassets/AppIcon.appiconset` contains no icon images. | Fixed (custom CoreGraphics icon + `docs/assets/AppIcon-1024.png`) |
| I-22 | Low | Data | `SwiftDataPersistenceService.saveSettings` does not copy `notificationSettings` onto existing `AppSettings` record! | Fixed (regression test + mutation check verified) |
| I-23 | Low | Privacy/Docs | `README.md` still contains stale "stay private on GitHub" paragraph (from `origin/main` merge) and outdated macOS 14 / iOS 16 requirements. | Fixed |
| I-24 | Medium | Logic | `DataExportService.replaceAllData` silently swallows `importSettings` errors and `deletePerson` errors; `SettingsService` error handling needs proper test coverage. | Fixed |
| I-25 | Medium | UI | `TeamGridView.swift` uses `isPresented: .constant(importCoordinator.importErrorMessage != nil)` and `MenuBarContent.swift` lacks quick Open Main Window / Settings actions and uses `.buttonStyle(.plain)` without hover affordance. | Fixed |
| I-26 | Low | Safety | `KnowYourTeam` tests/UI tests & `KnowYourCore` test helpers: remove commented-out dead code, clean compiler warnings (`#UnnecessaryEffectMarker`, `#VariableNeverMutated`, `#NoUsage`). | Fixed in `KnowYourCore`, `KnowYourCoreTests`, `KnowYourTeam`, `KnowYourTeamTests`; `KnowYourTeamUITests` Swift 6 `@MainActor` warnings remain to clean during QA |

## Found & Fixed During Remote QA Rounds 1–2 (2026-12-29)

| ID | Round | Severity | Area | Description | Status |
|---|---|---|---|---|---|
| I-27 | R1 | Visual | `TeamPillView` | Selected `"All Teams"` pill drew a stray hollow white circle next to the icon because the inner dot filled with `Color.accentColor` on a solid accent gradient capsule. | Fixed (removed redundant dot) |
| I-28 | R1 | Visual | `TeamGridView` / `PersonView` | Compact iPhone 3-column `110x145` cards truncated `"Owen Gallag..."`; missing outer scroll padding on grid. | Fixed (2-column compact layout, generous padding, `.headline` name, `.scrollEdgeEffectStyle(.soft, for: .bottom)`) |
| I-29 | R1 | UX | `EmptyStateComponent` | First-launch empty state stacked two separate empty states (`No Team Members` + `No Teams`). | Fixed (`CombinedEmptyStateComponent` unified welcome screen) |
| I-30 | R1 | Visual | `PersonProfileView` | Compact iPhone segmented control truncated `"Relationshi..."`; `LazyVGrid` broke `"Woodworking"` across two lines; sparse iPad/macOS sidebar. | Fixed (scrollable pill strip + `ScrollViewReader`, `FlowLayout`, enriched sidebar with team pills & facts) |
| I-31 | R1 | Visual/UX | `SettingsView` | Pushed iOS Settings showed both `< Back` and `Done`; About Version wrapped clumsily across lines. | Fixed (`showsDoneButton` parameter, clean two-line right-aligned Version readout) |
| I-32 | R1 | Visual | `TeamManagementView` | Team rows lacked member counts and truncated descriptions to 1 line; Add Member buttons floated detached at bottom. | Fixed (member count + 2-line descriptions, anchored `.bar` footer) |
| I-33 | R2 | Bug | `SettingsView` | `NotificationSettingsDetailView` showed duplicate `"Remind me"` label above the lead-time picker (`Text` + unhidden `Picker` label). | Fixed (`.labelsHidden()` + `.fixedSize()`) |
| I-34 | R2 | Visual | `SettingsView` | `QuietHoursRow` wrapped `"Overnight Quiet Hours"` awkwardly next to `ACTIVE` badge and action buttons on compact iPhone. | Fixed (label on row 1, time + badge on row 2) |
| I-35 | R2 | Bug | `PersonProfileView` / `GoldenFixtureSeeder` | Point-in-time activities displayed `"Dec 18, 2026 at 19:56 – Present"`; parent fixture birthday was `-29` years (younger than Ethan). | Fixed (`openEndedLabel: nil` for activities, `startOfDay`, realistic relative ages) |
| I-36 | R2 | Bug | `MenuBarContent` / `KnowYourTeamApp` | `openWindow(id: "")` lacked an explicit `WindowGroup(id: "main")`; menu bar action rows lacked hover affordance. | Fixed (`WindowGroup(id: "main")`, `MenuBarActionRow`) |
| I-37 | R2 | Build | `Inject Git Version` | Incremental Release build skipped `Inject Git Version` (Xcode CLI lacks `run-on-every-build`), overwriting `Info.plist` with `0.0.0 / 0`. | Mitigated (always run clean Release build; document 1-click Xcode GUI toggle in `NEEDS_HUMAN.md`) |

## Found & Fixed During Remote QA Round 3 (2026-12-29)

| ID | Round | Severity | Area | Description | Status |
|---|---|---|---|---|---|
| I-38 | R3 | Visual | `SettingsView` (`QuietHoursRow`) | On compact iPhone, `"22:00 – 08..."` and `"12:30 – 13..."` truncated because dot, title, time, badge, toggle, pencil, and trash shared a single row. | Fixed (2-row layout: dot + title + toggle on row 1, time + badge + pencil/trash on row 2) |
| I-39 | R3 | Contrast | `TeamManagementView` | `"4 members"` used `.foregroundStyle(.tertiary)`, producing low contrast on the selected Dark Mode sidebar row. | Fixed (`.foregroundStyle(.secondary)` + `.medium`) |
| I-40 | R3 | Visual | `GoldenFixtureSeeder` | `onboardDate` / `company.startDate` / `role.startDate` retained wall-clock time (`"Oct 29, 2024 at 20:15 – Present"`). | Fixed (`calendar.startOfDay(for:)`) |
| I-41 | R3 | Visual | `PersonProfileView` | Faint 0.5pt white rectangle stroked all four edges of the two-column sidebar in Dark Mode. | Fixed (clean trailing `Divider()`) |
| I-42 | R3 | Tests | `EmptyStateComponent` | Unified welcome screen used `empty.state.add.person.button` instead of existing UI-test ID `empty.state.add.member.button`. | Fixed (restored `empty.state.add.member.button`) |

## Known Non-Blocking Test Notes (Round 4)

| ID | Round | Severity | Area | Description | Status |
|---|---|---|---|---|---|
| I-43 | R4 | Tests | `KnowYourTeamUITests` | Pre-existing Swift 6 `@MainActor` warnings in UI test files; `testAddPersonFlow` hit Simulator keyboard-focus flake on `First Name` TextField and `testAddAnotherTeamFromPlusMenu` flaked once on teardown `BackButton` (passed in Run 1). `testAddTeamFormValidation`, `testTeamColorEnum`, and `testTeamCreationWithColor` all passed 3/3 serially on iOS 26.5. | Logged (see `NEEDS_HUMAN.md`) |
| I-44 | R4 | Tooling | Remote macOS UI capture | Headless SSH lacks Screen Recording TCC permission for `screencapture`, and transferred hardened-runtime `.app` bundles hit `_libsecinit_appsandbox` XPC wait over SSH. Xcode 27.0 macOS Release build verified green (`0` warnings). | Logged (see `NEEDS_HUMAN.md`) |
