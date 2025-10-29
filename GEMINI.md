# Gemini Project Notes: KnowYour

This document contains essential information for working on the KnowYour project.

## Project Architecture

-   **Target Platforms**: macOS 26 / iOS 26
-   **Design System**: Liquid Glass Design Language (Modern SwiftUI with material-based UI)
-   **Module Structure**:
    -   **KnowYourCore**: Shared foundation with data models, persistence, and business logic.
    -   **KnowYourTeam**: Primary application for professional relationship management.

## Development Setup

### Prerequisites

-   Xcode 15.0 or later
-   macOS 14.0 or later
-   iOS 16.0 or later

### Running Tests

To run UI tests from the command line, use a command like this:

```bash
xcodebuild test -workspace {WORKSPACE_NAME}.xcworkspace -scheme {SCHEME_NAME} -destination "platform=iOS Simulator,id={SIMULATOR_ID}" -only-testing:{TEST_TARGET}/{TEST_FILE} CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO
```

-   `{WORKSPACE_NAME}`: `KnowYourTeam`
-   `{SCHEME_NAME}`: `KnowYourTeam`
-   `{SIMULATOR_ID}`: The ID of the simulator (e.g., from `xcrun simctl list`).
-   `{TEST_TARGET}`: e.g., `KnowYourTeamUITests`
-   `{TEST_FILE}`: e.g., `AddRelationshipFlowUITests`

## Definition of Done

-   **Unit Testing**: Comprehensive unit tests for all new functionality (80% coverage).
-   **Build Verification**: Builds successfully on macOS and iOS without errors or warnings.
-   **Test Execution**: All existing tests pass on both platforms.
-   **Version Control**: Follow conventional commit format. All development on `main` branch.
-   **Code Style**: Follow Swift API Design Guidelines.
-   **UI Design**: Comply with Liquid Glass design standards and Apple HIG.

## Development Workflow

1.  **Plan**: Identify the module and plan the implementation and tests.
2.  **Implement**: Start with `KnowYourCore` if applicable, then implement UI in `KnowYourTeam`.
3.  **Complete**: Run tests, verify build, and commit with a meaningful message.

## Code Quality

-   **File Organization**: Follow the existing structure (e.g., `Models`, `Services`, `Views`).
-   **Naming Conventions**: Use descriptive names (e.g., `PersonManaging`, `EventProviding`).

## Commit Message Format

Use conventional commit format: `type(scope): description`

-   **Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`
-   **Scopes**: `core`, `team`, `ui`, `data`, `sync`, etc.

## Technology Choices

-   **UI**: SwiftUI with Liquid Glass materials (`.ultraThinMaterial`, `.regularMaterial`).
-   **Data**: Core Data + CloudKit for persistence and sync.
-   **Concurrency**: Combine and Swift Concurrency (async/await).
-   **Testing**: XCTest for unit and UI tests.

## Navigation

-   **Pattern**: Centralized Router (`Router.swift`) with a `Route` enum and `NavigationPath`.
-   **Implementation**: `NavigationStack` in `ContentView` is the root. Features navigate by calling methods on the `Router` object.

## Design System: Liquid Glass

-   **Tokens**: Use `DesignTokens` for all colors, opacities, spacing, fonts, etc.
-   **Materials**: Do not apply `.opacity()` directly to materials. Use gradient overlays for depth.
-   **Styles**: Use shared styles like `GlassCapsuleStyle` where applicable.
-   **Semantic Colors**: Use semantic colors like `.primary`, `.secondary`, and `.accentColor`.