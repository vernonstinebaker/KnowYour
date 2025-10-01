# AGENTS.md - Development Guidelines

## Project Architecture

### Platform & Design Target
- **Target Platforms**: macOS 26 / iOS 26
- **Design System**: Liquid Glass Design Language
- **Development Approach**: Modern SwiftUI with material-based UI

### Product Strategy
The KnowYourTeam ecosystem is designed with a modular architecture to support future expansion:

- **KnowYourTeam** (Primary focus) - Professional relationship management for leaders and managers
- **KnowYourFriends** (Future expansion) - Personal relationship management for friends and family
- **KnowYourCore** (Shared foundation) - Common data models, persistence, and business logic

### Module Structure

#### KnowYourCore
**Purpose**: Shared foundation containing all core functionality
**Contains**:
- Data models (Person, Event, Interest, etc.)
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

## Definition of Done

Every development task must meet the following criteria before being considered complete:

### 1. Unit Testing
- [ ] Create comprehensive unit tests for all new functionality
- [ ] Achieve minimum 80% code coverage for new code
- [ ] Test both happy path and edge cases
- [ ] Mock external dependencies appropriately

### 2. Build Verification
- [ ] Application builds successfully without errors on iOS
- [ ] Application builds successfully without errors on macOS
- [ ] Application builds without warnings on both platforms
- [ ] All compiler warnings addressed or explicitly documented
- [ ] Cross-platform compatibility verified for shared KnowYourCore module
### 3. Test Execution
- [ ] All existing tests continue to pass on iOS
- [ ] All existing tests continue to pass on macOS
- [ ] All new tests pass on both platforms
- [ ] No test failures or flaky tests introduced on either platform

### 4. Version Control
- [ ] Build successful and all tests passing
- [ ] Code committed with meaningful, descriptive commit message
- [ ] Code pushed directly to main branch (mainline development)
- [ ] Follow conventional commit format: `type(scope): description`
- [ ] **No branching**: All development happens directly on main branch
### 5. Code Style
- [ ] Follow Swift API Design Guidelines
- [ ] Use proper access control (private, internal, public)

### 6. Design Patterns
- [ ] Apply SOLID principles:
  - **S**ingle Responsibility Principle
  - **O**pen/Closed Principle
  - **L**iskov Substitution Principle
  - **I**nterface Segregation Principle
  - **D**ependency Inversion Principle
- [ ] Implement appropriate design patterns (MVVM, Repository, Factory, etc.)
- [ ] Use dependency injection for testability
- [ ] Follow protocol-oriented programming where appropriate

### 7. Code Organization
- [ ] Prefer smaller, focused files over large multipurpose files
- [ ] Follow Single Responsibility Principle (SRP) for classes and structs
- [ ] Group related functionality into appropriate modules
- [ ] Use clear, descriptive naming conventions
- [ ] Maintain consistent file and folder structure

### 8. UI Design Compliance
- [ ] Follow UI Design Guide specifications for macOS 26/iOS 26 (see UI-DESIGN-GUIDE.md)
- [ ] Implement Liquid Glass design patterns with proper material layering
- [ ] Use ultra-thin materials (.ultraThinMaterial.opacity(0.05)) for toolbar elements
- [ ] Apply regular materials with gradient overlays for interactive elements
- [ ] Implement proper color scheme and accessibility standards
- [ ] Use consistent typography hierarchy and spacing
- [ ] Ensure proper component sizing and interaction patterns
- [ ] Apply modern visual effects: translucent materials, subtle shadows, and depth layering
- [ ] Test UI across different device sizes and accessibility settings
- [ ] Verify design consistency between iOS and macOS platforms
- [ ] Validate Liquid Glass transparency levels match Apple Photos app standards

## Development Workflow

### 1. Planning Phase
- Identify which module(s) the feature belongs to (Core, Team, or Friends)
- Design interfaces and protocols in KnowYourCore if shared functionality
- Plan unit test strategy before implementation

### 2. Implementation Phase
- Start with KnowYourCore implementation (data models, business logic)
- Follow UI Design Guide for macOS 26/iOS 26 Liquid Glass implementation
- Apply Liquid Glass design patterns using SwiftUI materials with proper opacity levels
  - Toolbar elements: `.ultraThinMaterial.opacity(0.05)`
  - Interactive elements: `.regularMaterial` with gradient overlays
  - Stroke overlays: `Color.white.opacity(0.3)` maximum
- Ensure accessibility compliance and cross-platform compatibility
- Implement proper error handling and loading states with smooth animations
### 3. Completion Phase
- Run full test suite
- Perform build verification
- Code review (if working in team)
- Commit and push directly to main branch with meaningful message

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
- Unit tests for all business logic in KnowYourCore
- UI tests for critical user workflows
- Integration tests for persistence and sync functionality
- Mock external dependencies and services
- Accessibility testing for VoiceOver and Dynamic Type
- Cross-platform testing (iOS and macOS)
- Design consistency verification

## Documentation Requirements

### Required Documentation Files
- **AGENTS.md**: Development guidelines and workflow (this file)
- **UI-DESIGN-GUIDE.md**: Comprehensive UI design specifications and standards
- **README.md**: Project overview, setup instructions, and basic usage
- Code documentation using Swift DocC format for public APIs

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
### Why Mainline Development?
1. **Simplicity**: No complex branching strategies to manage
2. **Continuous Integration**: All changes integrated immediately
3. **Faster Feedback**: Issues discovered quickly
4. **Reduced Merge Conflicts**: No long-lived branches to merge
5. **Quality Gates**: Strong definition of done ensures main stays stable

### Why Modular Architecture?
1. **Separation of Concerns**: Core logic separated from UI
2. **Reusability**: Shared code between Team and Friends versions
3. **Testability**: Easier to unit test business logic
4. **Maintainability**: Smaller, focused modules
5. **Future Expansion**: Easy to add new product variants

### Technology Choices
- **SwiftUI**: Modern, declarative UI framework with material support
- **Core Data + CloudKit**: Robust local storage with cloud sync
- **Combine**: Reactive programming for data flow
- **Swift Concurrency**: Modern async/await patterns
- **Liquid Glass Materials**: `.ultraThinMaterial`, `.regularMaterial` with custom opacity
- **XCTest**: Comprehensive testing framework for UI and business logic

---

*This document should be updated as the project evolves and new patterns or requirements emerge.*