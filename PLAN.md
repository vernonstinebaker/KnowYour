# Test Plan for Improving Code Coverage in KnowYourCore

<!-- FLEET-LEDGER-BEGIN -->
## Session Recovery & Status Ledger — read this first

| Field | Value |
|---|---|
| Status | `done` |
| Current phase | Phase 4: Publishing Complete |
| Next step | Ready for future feature work (optional UI-test Swift 6 cleanup & interactive macOS capture noted in `NEEDS_HUMAN.md`) |
| Last verified commit | `c142756` (Gitea & GitHub push mirror verified matching; portfolio updated at `5cadf86`) |
| Build/Test gate | `make lint` (0 violations, 0 format diffs); `KnowYourCoreTests` 360/360 (0 warnings); `KnowYourTeamTests` 83/83 (0 non-UI warnings); clean Release builds on Xcode 27.3 & 27.0 (0 warnings, `codesign --verify --deep --strict` OK) |
| Last verification | 2026-12-29 — 5 remote QA/polish rounds complete (Round 5 zero visual/functional flaws) |
| Files currently dirty | Final docs & `docs/screenshots/` about to be committed and pushed |
| Blockers | None |

**Status values:** `not_started` · `in_progress` · `blocked` · `phase_complete` · `done`.

### Agent handoff / recovery protocol

1. Read `AGENTS.md`, then this ledger.
2. Run `git status -sb` and `git log -5 --oneline`. Compare HEAD with **Last verified commit**.
3. If the tree is dirty, inspect the diff before changing anything; never discard unknown work.
4. Run the baseline build/test gate before making edits.
5. Work phase by phase following TDD (failing test → minimal fix → refactor → mutation check), updating this ledger and committing each working milestone.
<!-- FLEET-LEDGER-END -->


This plan outlines steps to increase test coverage for several files in `KnowYourCore` framework to at least 80%.

## Current Status Assessment

**✅ COMPLETED:** All existing tests are passing (309 tests in 53 suites)

**❌ MISSING IMPLEMENTATIONS:** The following test areas from PLAN.md are not yet implemented:

### 1. **NotificationSettingsTests.swift** - 0% COMPLETE
- **Target:** 77% coverage, currently at 77.42% ✅ 
- **Status:** File exists but is essentially empty (0 lines)
- **Needed:** 15+ test cases for NotificationSettings Codable conformance
- **Priority:** HIGH

### 2. **Relationship Codable Tests** - 0% COMPLETE  
- **Target:** 80% coverage, currently at 62.0%
- **Status:** No Codable tests exist in RelationshipTests.swift
- **Needed:** Encoding/decoding tests for Relationship model
- **Priority:** HIGH

### 3. **TeamService Soft Delete Tests** - 0% COMPLETE
- **Target:** 80% coverage, currently at 50.19%
- **Status:** No soft delete workflow tests exist
- **Needed:** Tests for `softDeleteTeam`, `getArchivedTeams`, `restoreTeam`, `team(for:)` with archived teams
- **Priority:** HIGH

### 4. **SettingsService Error Handling** - 0% COMPLETE
- **Target:** 80% coverage, currently at 67.66%
- **Status:** Missing error scenario tests
- **Needed:** Mock PersistenceService error handling tests
- **Priority:** MEDIUM

## Original Problem Analysis

The original failing tests mentioned in the problem description (`testRelationshipHashable`, `testSoftDeleteTeamAndArchivedTeams`, `testTeamForArchivedTeam`, `testSelectedTeamComputedProperty`) **do not exist in the current codebase**. This suggests:

1. Those tests were removed/renamed from a previous implementation
2. The problem description referred to a different branch/version  
3. Those tests need to be implemented according to PLAN.md specifications

**Current Status:** All existing tests pass, but coverage goals in PLAN.md are not met.

<!-- FLEET-MODERNIZATION-CHECKLIST-BEGIN -->
## Fleet Modernization & Compliance Checklist (2026-12-29)

### Phase 0: Preflight & Baseline
- [x] Read `AGENTS.md`, `~/Programming/Swift/AGENTS.md`, and the Status Ledger above
- [x] Inspect `git status -sb`, `git log -5 --oneline`, and any pre-existing dirty files
- [x] Record baseline build/test results in `PROGRESS.md` (and load relevant `~/.agents/skills/`)

### Phase 1: Standards, Signing & Tooling Gaps
- [x] Wire conditional `Inject Git Version` build phase (`YYYY.M.D`, `YYYYMMDDNN`, `GitCommit`) and display in Settings/About
- [x] Migrate `ObservableObject` / Combine view models to `@MainActor @Observable`
- [x] Finish migrating remaining `XCTest` tests to Swift Testing (`@Suite`, `@Test`, `#expect`)
- [x] Add `.swiftlint.yml` matching `LLMChat` / `llmserverplus` strict baseline
- [x] Add `.swiftformat` matching `LLMChat` / `llmserverplus`
- [x] Add `Makefile` targets (`lint`, `check`, `test`, `dead-code`) matching `LLMChat`

### Phase 2: Architecture & Test Modernization (TDD)
- [x] Audit existing features/tests before planning code changes (do not rewrite working logic needlessly)
- [x] Complete any `@Observable` and Swift Testing migrations with failing-test-first TDD + mutation checks
- [x] Remove unused code / compiler warnings; run `swiftlint --strict` and `swiftformat --lint`

### Phase 3: Craft, QA & Polish
- [x] Run 5 full test/fix/polish rounds: clean Release builds (0 warnings, `codesign --verify --deep --strict`), synthetic-fixture screenshots (Light/Dark, small/large windows, iPhone/iPad where supported), edge/error/offline stress tests, `ISSUES.md` fixes
- [x] Keep `README.md`, `DESIGN.md` (if UI app), `ISSUES.md`, `DECISIONS.md`, `PROGRESS.md`, and `NEEDS_HUMAN.md` current

### Phase 4: Visibility-Compliant Publishing
- [x] Push `main` to Gitea (`orangepi`) source of truth
- [x] Create/verify public GitHub push mirror (`sync_on_commit: true`, `interval: "8h0m0s"`) and confirm matching HEAD
- [x] Update `~/Programming/Websites/portfolio` (`index.html`, `projects/`, `assets/`, `data/stats-config.json`, `data/stats.js`) following `portfolio/AGENTS.md` and `portfolio/PLAN.md`
<!-- FLEET-MODERNIZATION-CHECKLIST-END -->
