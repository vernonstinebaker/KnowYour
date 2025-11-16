# Test Plan for Improving Code Coverage in KnowYourCore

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