# AGENTS.md - Development Guidelines

## Project Architecture

### Platform & Design Target
- **Target Platforms**: macOS 26 / iOS 26
- **Design System**: Liquid Glass Design Language
- **Development Approach**: Modern SwiftUI with material-based UI
- **Standards**: Follow Apple standards and guidelines including HIG and Liquid Glass recommendations

### Product Strategy
The KnowYour ecosystem is designed with a modular architecture to support future expansion:

- **KnowYourCore** (Shared foundation) - Common data models, persistence, and business logic
- **KnowYourTeam** (Primary focus) - Professional relationship management for leaders and managers
- **KnowYourFriends** (Future expansion) - Personal relationship management for friends and family
- **KnowYour<?>** (Future expansion) - KnowYourClients, KnowYourProspects, KnowYourRenters, etc.

### Module Structure

#### KnowYourCore
**Purpose**: Shared foundation containing all core functionality
**Contains**:
- Data models (Person, Team, TeamMembership, Interest, etc.)
- Persistence layer (Core Data, CloudKit integration)
- Business logic and services
- Networking and sync functionality
- Utilities and extensions
- Core validation and business rules

#### KnowYourTeam
**Purpose**: Professional relationship management UI and team-specific features
**Contains**:
- SwiftUI views and view models
- Team-specific UI components
- Professional workflow screens
- Team management features
- Work-focused templates and presets

#### KnowYourFriends (Future)
**Purpose**: Personal relationship management UI and friend-specific features
**Contains**:
- Personal relationship UI components
- Friend-focused workflow screens
- Social event management
- Personal templates and presets

## Development Setup

### Building the Project

1. **Prerequisites**:
   - Xcode 16.0 or later (required for iOS 26 SDK)
   - macOS 14.0 or later for development
   - iOS 26.0 Simulator for testing

### Running Tests

**Primary Testing Platform**: iOS Simulator (iPhone 17 Pro Max, iOS 26.0)

**Testing Strategy**: Automated testing is focused on iOS platform only. macOS testing is performed manually to avoid platform-specific accessibility rendering differences that would require extensive conditional test logic.

**Command Line**:
   ```zsh
   # Run all tests (iOS only)
   xcodebuild test -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0'
   
   # Run specific test class
   xcodebuild test -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0' -only-testing:KnowYourTeamUITests/AddPersonFlowUITests
   
   # Build without running tests
   xcodebuild build -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0'
   ```

**Finding Available Simulators**:
   ```zsh
   xcrun simctl list devices --json
   
   # Show build destinations for the project
   xcodebuild -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -showdestinations
   ```

**UI Test Base Class**: All UI tests should inherit from `KnowYourTeamUITestBase` which provides:
- Automatic app launching with proper test flags (`-UITesting`)
- Test data cleanup in `tearDownWithError()`
- Shared navigation helpers and accessibility identifiers
- Consistent timeout and delay constants

**Note**: Do NOT call `app.launch()` directly in individual tests. The base class handles this in `setUpWithError()`. Tests that need specific initial state should use helper methods like `seedMinimumPeople()` or `createUniqueTestPerson()`.

**Platform-Specific Testing**:
- **iOS**: Full automated test coverage with UI and unit tests
- **macOS**: Manual testing only due to SwiftUI accessibility rendering differences between platforms
- **Cross-Platform Core Logic**: Unit tests in KnowYourCore run on both platforms to ensure business logic consistency

## Definition of Done

Every development task must meet these criteria:

**Testing**
- Create comprehensive unit tests for all new functionality (80% coverage minimum)
- Test happy path and edge cases, mock external dependencies
- All existing tests pass on macOS and iOS, no flaky tests introduced

**Build & Quality**
- Application builds without errors/warnings on both platforms
- Cross-platform compatibility verified for KnowYourCore
- Follow Swift API Design Guidelines and SOLID principles
- Use appropriate design patterns (MVVM, Repository, Factory, etc.)

**Code Organization**
- Prefer smaller, focused files; follow SRP for classes/structs
- Group related functionality in appropriate modules
- Use clear, descriptive naming; maintain consistent structure

**UI Design**
- Follow Liquid Glass standards and Apple HIG
- Use `.toolbarMaterial()` (pure `.ultraThinMaterial`, no `.opacity()`)
- Apply regular materials with gradient overlays for interactive elements
- Test across device sizes and accessibility settings
- Verify iOS/macOS design consistency

## Code Quality Standards

### File Organization
```
KnowYourCore/
├── Models/
├── Services/
├── Persistence/
├── Networking/
├── Utilities/
└── Extensions/

KnowYourTeam/
├── Views/
├── ViewModels/
├── Components/
├── Workflows/
└── Resources/
```

### Naming Conventions
- Use descriptive, self-documenting names
- Avoid abbreviations unless widely understood
- Use verb phrases for functions, noun phrases for properties
- Prefix protocols with appropriate descriptors (e.g., `PersonManaging`, `EventProviding`)

### Testing Strategy
- **Unit tests** for all business logic in KnowYourCore (run on both iOS and macOS)
- **UI tests** for critical user workflows (iOS Simulator only)
- **Integration tests** for persistence and sync functionality
- **Mock external dependencies and services**
- **Accessibility testing** for VoiceOver and Dynamic Type
- **Design consistency verification**
- **Platform approach**: iOS-first automated testing with manual macOS testing due to SwiftUI accessibility rendering differences between platforms

### UI Test Patterns & Best Practices
- **Automatic Cleanup**: Persons created with shared methods are automatically deleted in `tearDown()` - no manual cleanup required
- **Unique Test Data**: Person names include timestamps to prevent conflicts between test runs
- **Team Setup**: Use `createTestPersonWithTeam()` for tests requiring team membership
- **Multiple Persons**: Tests can create multiple persons - all tracked and cleaned up automatically
- **Inheritance**: All UI test classes should inherit from `KnowYourTeamUITestBase` for shared functionality
- **Test Isolation**: Automatic cleanup ensures tests don't interfere with each other
- **Cross-Platform**: Shared methods work consistently across iOS and macOS platforms
- **Accessibility Identifiers**: Person-related UI elements use `person.fullName` (e.g., "New Person") as accessibility identifiers for reliable test targeting

## Documentation Requirements

### Required Documentation Files
- **AGENTS.md**: Development guidelines, unified work tracker (single source of truth)
- **README.md**: Project overview, setup instructions, high-level snapshot (points to AGENTS.md)
- Code documentation using Swift DocC format for public APIs
- **HISTORY.md**: Documents changes to the application as they are performed

## Commit Message Format

Use conventional commit format:
```
type(scope): description

[optional body]

[optional footer]
```

**Types**: feat, fix, docs, style, refactor, test, chore
**Scopes**: core, team, friends, ui, data, sync, etc.

**Examples**:
- `feat(core): add Person data model with validation`
- `fix(team): resolve crash when adding new team member`
### Technology Stack
- SwiftUI, Core Data + CloudKit, Combine, Swift Concurrency, XCTest
- Liquid Glass design system (`.ultraThinMaterial`, `.regularMaterial` with gradient overlays)

---

## Navigation & Design System

### Navigation Pattern
Use centralized router with `NavigationStack`:
```swift
// In ContentView
NavigationStack(path: router.path) { ... }

// Navigate to route
router.navigate(to: .addPerson)
```

### Design System Guidelines
- **Materials**: Use `.toolbarMaterial()` (toolbars) and `.regularMaterial()` (interactive elements). **NEVER** apply `.opacity()` to materials.
- **Tokens**: Always use `DesignTokens` for colors, spacing, typography, gradients
- **Spacing**: `DesignTokens.Spacing.xs/s/m/l/xl/xxl` (4/8/12/16/20/24)
- **Corner Radius**: `DesignTokens.CornerRadius.small/standard/card/profile`
- **Typography**: `DesignTokens.Typography.body/headline/title3` or `scaledSystem(size:weight:for:)`

## Common Agent Tasks

### High-Priority Cleanup
- [ ] Eliminate remaining `try!` and `as!` usages in non-test, non-preview production code paths (KnowYourTeam views and related helpers). Prefer safe Schema initialization and explicit error handling for ModelContainer creation.

### Running Tests
```bash
# Run all tests
xcodebuild test -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0'

# Run specific test
xcodebuild test -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0' -only-testing:KnowYourTeamUITests/AddPersonFlowUITests

# Build without tests
xcodebuild build -workspace KnowYourTeam.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max,OS=26.0'
```

### Design System Quick Reference
```swift
// Materials - DO NOT apply .opacity()
.toolbarMaterial()                    // Toolbars: .ultraThinMaterial
.regularMaterial()                    // Interactive elements

// Spacing (DesignTokens.Spacing)
.xs(4), .s(8), .m(12), .l(16), .xl(20), .xxl(24)

// Corner Radius (DesignTokens.CornerRadius)
.small, .standard, .card, .profile

// Typography
DesignTokens.Typography.body
DesignTokens.Typography.headline
DesignTokens.Typography.scaledSystem(size: 13, weight: .regular, for: dynamicTypeSize)

// Example
VStack(spacing: DesignTokens.Spacing.m) {
    Text("Title")
        .font(DesignTokens.Typography.title3)
}
.background(DesignTokens.Gradients.cardBackground)
.cornerRadius(DesignTokens.CornerRadius.card)
```

### Finding Elements
```swift
// Accessibility identifiers are in AccessibilityIdentifiers struct
app.buttons[AccessibilityIdentifiers.plusMenuButton]
app.textFields[AccessibilityIdentifiers.firstNameField]

// Person cards use full name as identifier
app.buttons["John Smith"]
```

### Navigation Pattern
Use centralized router pattern:
```swift
// In ContentView
NavigationStack(path: router.path) { ... }

// Navigate to route
router.navigate(to: .addPerson)
```

## Troubleshooting

**Build fails with "No such module"**
- Clean build folder: `xcodebuild clean`
- Check workspace scheme: `KnowYourTeam.xcworkspace`

**Tests fail with "Element not found"**
- Verify accessibility identifier exists in code
- Check if element is in hierarchy: `app.debugDescription`
- Add wait: `element.waitForExistence(timeout: 5)`

**Simulator not found**
- List available: `xcrun simctl list devices --json`
- Use different device from list

**Swift 6 concurrency errors**
- Wrap main actor calls: `await MainActor.run { ... }`
- Ensure Sendable conformance for closures

## Historical Development Log

For detailed historical development entries, see [HISTORY.md](./HISTORY.md).

## Skills

Apple-published agent skills are installed in `~/.agents/skills/` (exported from Xcode 27 with `xcrun agent skills export`) and are auto-discovered by OpenCode. Load the relevant skill before working in its area — do not rely on training memory for these topics.

- **`swiftui-whats-new-27`** — SDK 27 SwiftUI changes. **Read before fixing any SwiftUI compile error after an SDK bump** — `@State` became a macro and the obvious fix is wrong (`references/state-macro.md`). Also `reorderable()` drag-to-reorder, `swipeActions()` outside `List`, toolbar overflow/visibility, `sheet(item:)` dialogs, `AsyncImage` caching.
- **`swiftui-specialist`** — Idiomatic SwiftUI — dataflow, `@Observable` invalidation, Environment/`@Entry`, animation, `ForEach`/`List` row identity, localization, soft-deprecated APIs.
- **`uikit-app-modernization`** — UIKit multi-window modernization — `UIScreen.main`, `interfaceOrientation`, app/scene lifecycle, safe-area inset updates.
- **`device-interaction`** — Verify UI on device or simulator — screenshots, UI hierarchy, touch interactions. Use when asked to confirm a UI change actually works.
- **`modernize-tests`** — Modernize tests — migrate XCTest to Swift Testing and adopt current patterns (`@Suite`, `@Test`, `#expect`).
- **`audit-xcode-security-settings`** — Audit and enable Xcode security build settings — compiler warnings, static analyzer checkers, Enhanced Security (pointer authentication, memory tagging, typed allocators, checked pointer arithmetic).

## Xcode project format

`KnowYourCore.xcodeproj` and `KnowYourTeam.xcodeproj` use the Xcode 27.2 JSON project format
(`project.xcproj`, not `project.pbxproj`) — the preferred format across this workspace.
`project.xcproj` is the source of truth: edit it directly (hierarchical JSON, no UUID
wrangling), then canonicalize with `xcprojformatter --update <Name>.xcodeproj`. For build
settings, targets, and groups prefer the `xcodeproj` CLI. Full reference: the workspace root
`AGENTS.md`.


<!-- FLEET-STANDARDS-BEGIN -->
## Fleet Standards & Alignment (2026-12-29)

Reference repositories: `~/Programming/Swift/AGENTS.md`, `~/Programming/Swift/LLMChat`, `~/Programming/Swift/llmserverplus`, `~/Programming/Swift/Stationhouse`, and `~/Programming/Swift/fleet-docs`.

### Visibility & Privacy
- **Visibility tier:** Public + Portfolio (existing portfolio entry)
- **Source of truth:** Gitea (`git@orangepi:vds/KnowYour.git` — verify exact repo name) with GitHub push mirror (`sync_on_commit: true`, `interval: "8h0m0s"`).
- **Portfolio:** Update `~/Programming/Websites/portfolio` (`index.html`, `projects/`, `assets/`, `data/stats-config.json`, `data/stats.js`) following `portfolio/AGENTS.md` and `portfolio/PLAN.md`.
- **License:** MIT (keep existing `LICENSE` intact).
- **Redaction:** Never expose private hostnames, LAN/Tailscale IPs, team IDs, tokens, or personal paths in code, fixtures, screenshots, or docs. Never mention Gitea, `orangepi`, or local paths in public portfolio HTML/SVG.
- **Current remotes:** `git@github.com:vernonstinebaker/KnowYour.git, git@orangepi:vds/KnowYour.git`

### Skills to Consult
Load the relevant skills from `~/.agents/skills/` before editing code or tests:
`swiftui-specialist`, `swiftui-whats-new-27`, `modernize-tests`, `audit-xcode-security-settings`, `device-interaction`, `llmchat-mac-settings-ui` (for macOS Settings screens).

### Architecture & Code Style
- **Swift 6 strict concurrency**; target SDK 27 / current macOS & iOS deployment targets where feasible.
- **State management:** `@MainActor @Observable` (avoid `ObservableObject` and Combine for new/migrated state).
- **UI-free core logic:** Keep reusable parsers, models, networking, and DTOs Foundation-only (e.g., `<App>Kit` SwiftPM library) with zero SwiftUI/UIKit imports.
- **Testing:** Prefer **Swift Testing** (`@Suite`, `@Test`, `#expect`) following a strict TDD loop (Red → Green → Refactor) plus mutation checks on critical invariants.
- **Lint & format:** Match sibling Swift repos with `.swiftlint.yml` (`swiftlint --strict`) and `.swiftformat` (`swiftformat --lint`). One primary type per file; no force-unwraps in production code.
- **Authoritative plan:** Keep `PLAN.md` (including its Session Recovery & Status Ledger) updated at every milestone.
- **UI testing & screenshots:** Skip macOS/iOS UI tests (`*UITests` / `*MacUITests`) and interactive Simulator launches on the headless build host (to avoid taking over the screen); run UI tests and screenshot capture on the remote desktop Mac over SSH, staging in `/tmp`, and shut down booted simulators immediately afterward.

### Xcode Project, Signing & Versioning
- **Xcode project format:** Xcode 27.2 JSON `project.xcproj` (never `project.pbxproj`, never XcodeGen). Canonicalize with `xcprojformatter --update` after edits; use `xcodeproj` CLI for settings/targets/groups.
- **Signing:** Never commit `DEVELOPMENT_TEAM` in the project file. Use `Config/Signing.xcconfig` (`#include? "Local.xcconfig"`), a gitignored `Config/Local.xcconfig` symlink to `/Users/vds/Config/Local.xcconfig`, and a committed `Config/Local.xcconfig.example` placeholder (see `fleet-docs/docs/xcode-local-xcconfig.md`).
- **App versioning (`Inject Git Version`):** Conditional build phase writing `CFBundleShortVersionString` = `YYYY.M.D`, `CFBundleVersion` = `YYYYMMDDNN`, and `GitCommit` = short hash **only when changed** (preserving the incremental CodeSign seal). Display all three in Settings/About (see `fleet-docs/docs/app-versioning.md`). Deploy macOS bundles with `ditto` and verify `codesign --verify --deep --strict`.
- **App icon:** Add a custom app icon (`Assets.xcassets/AppIcon.appiconset/` + `docs/assets/AppIcon-1024.png`) if missing; **leave existing app icons untouched**.
- **Release & deploy:** Build for Release (0 warnings, verified `codesign --verify --deep --strict`), deploy to the appropriate platforms/devices (using `ditto` for macOS `.app` bundles; log human-gated device/store steps in `NEEDS_HUMAN.md`), update docs, commit, and push to Gitea.
<!-- FLEET-STANDARDS-END -->
