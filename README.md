# KnowYourTeam

Transform yourself from being a good manager/friend to a **great** manager/friend.

## Overview

KnowYourTeam is a multiplatform SwiftUI application (macOS, iOS, iPadOS) designed to help you remember the details that matter about the people in your life — teammates, collaborators, and friends.

## Features

- **People Grid & Recognition:** Adaptive grid of team members with team filter pills, instant search by name or title, sorting (first/last name, ascending/descending), multi-select actions, and clean gradient-initial placeholders when no photo is set.
- **Rich Profiles:** Adaptive two-column layout on macOS and iPad (single column on iPhone) covering Overview, Team History, Relationships, Employment History (companies and roles), and Activity timelines with full edit/validation/discard-summary flows.
- **Team Management & History:** Create, edit, archive (soft-delete), and restore teams while preserving historical `TeamMembership` records and analytics (current members, total unique members, average tenure, turnover rate).
- **Reminders & Quiet Hours:** Local `UNUserNotificationCenter` reminders for birthdays, work anniversaries, and upcoming activities with configurable lead times, per-person overrides, and midnight-crossing quiet hours windows.
- **Import & Export:** Scoped JSON exports (all data, single team, or single person) with SHA-256 checksum validation and Merge/Replace import preview.
- **macOS Menu Bar Extra & Shortcuts:** Quick access to recent people, Add Person (`⌘N`), Add Team (`⇧⌘N`), Manage Teams (`⇧⌘T`), and Settings.
- **Fleet Versioning:** Date-based version stamping via conditional `Inject Git Version` build phase (`YYYY.M.D (YYYYMMDDNN, shortHash)`), displayed in Settings → About.

## Privacy & Storage

- All relationship data is stored **locally on-device** using SwiftData.
- No analytics SDKs, no telemetry, no third-party data sharing.
- Launch with `-GoldenFixtures` to inspect the app with 100% synthetic, in-memory fixture data and programmatic avatars (never touches your persisted store).

## Requirements

- **macOS:** macOS 26.0 or later
- **iOS / iPadOS:** iOS 26.0 or later
- **Build tools:** Xcode 27.x (uses the Xcode 27.2 JSON `project.xcproj` format), Swift 6 strict concurrency

## Getting Started

1. Clone the repository:
   ```sh
   git clone https://github.com/vernonstinebaker/KnowYour.git
   cd KnowYour
   ```
2. Optional local signing setup (never commit `DEVELOPMENT_TEAM`):
   ```sh
   cp Config/Local.xcconfig.example Config/Local.xcconfig
   # Edit Config/Local.xcconfig with your Apple Development Team ID
   ```
3. Open `KnowYourTeam.xcworkspace` in Xcode, select the `KnowYourTeam` scheme, and run.

### Quality Gates & Tests

Use the `Makefile` targets or run `xcodebuild` directly:

```sh
make lint          # swiftlint --strict + swiftformat --lint
make build-mac     # macOS build
make build-ios-sim # iOS Simulator build (no signing)
make test-core     # KnowYourCore Swift Testing suite (macOS)
make test-team     # KnowYourTeam Swift Testing suite (macOS, skips UI tests)
```

For synthetic fixture screenshots and interactive testing:
- Pass `-GoldenFixtures` to seed deterministic fictional teams, people, and histories in memory.
- Run XCUIAutomation UI tests (`KnowYourTeamUITests`) only on an iOS Simulator (e.g., `make test-ui IOS_SIM="iPhone 17 Pro Max"`).

## Honest Strengths & Current Limitations

**Strengths**
- Clean modular split between `KnowYourCore` (SwiftData models, services, analytics, export/import, version metadata) and `KnowYourTeam` (adaptive SwiftUI UI across macOS, iOS, iPadOS).
- Swift 6 strict concurrency with `@MainActor @Observable` state management (zero `ObservableObject`/Combine dependencies) and Swift Testing unit/integration suites.
- Custom App Icon (Light, Dark, Tinted), macOS Settings sidebar shell, Liquid Glass materials with Reduce Transparency and Reduce Motion support.

**Limitations**
- CloudKit / cross-device sync is not yet wired; persistence is local SwiftData + manual JSON export/import.
- Real notification banner delivery, camera capture, and App Store Connect distribution require physical device testing and developer credentials (tracked in `NEEDS_HUMAN.md`).
- Some large view files (e.g., `PersonProfileView.swift`, `TeamManagementView.swift`) are candidates for future decomposition into smaller subviews.

## Documentation

- [`AGENTS.md`](./AGENTS.md) — development guidelines and fleet conventions
- [`PLAN.md`](./PLAN.md) — modernization roadmap and session recovery ledger
- [`DESIGN.md`](./DESIGN.md) — visual identity, contrast, typography, and layout specs
- [`DECISIONS.md`](./DECISIONS.md) — architectural decisions
- [`ISSUES.md`](./ISSUES.md) — audited issues and fix tracking
- [`PROGRESS.md`](./PROGRESS.md) — milestone progress log
- [`NEEDS_HUMAN.md`](./NEEDS_HUMAN.md) — human-gated physical device / distribution items
- [`docs/screenshots/`](./docs/screenshots/) — synthetic-fixture screenshots across iPhone and iPad (Light & Dark)

## License and Support

This project is licensed under the MIT License (see [LICENSE](./LICENSE)). The software is provided "as is", without warranty of any kind, including merchantability or fitness for a particular purpose. There is no guarantee of ongoing development, maintenance, or support.
