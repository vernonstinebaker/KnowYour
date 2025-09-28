# AGENTS.md - Development Guidelines

## Project Architecture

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
- [ ] Application builds successfully without errors
- [ ] Application builds without warnings
- [ ] All compiler warnings addressed or explicitly documented

### 3. Test Execution
- [ ] All existing tests continue to pass
- [ ] All new tests pass
- [ ] No test failures or flaky tests introduced

### 4. Version Control
- [ ] Build successful and all tests passing
- [ ] Code committed with meaningful, descriptive commit message
- [ ] Code pushed to appropriate branch
- [ ] Follow conventional commit format: `type(scope): description`

### 5. Swift Standards
- [ ] Follow Swift 6.2 standards and best practices
- [ ] Use modern Swift features appropriately
- [ ] Implement proper error handling with Result types or async/await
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

## Development Workflow

### 1. Planning Phase
- Identify which module(s) the feature belongs to (Core, Team, or Friends)
- Design interfaces and protocols in KnowYourCore if shared functionality
- Plan unit test strategy before implementation

### 2. Implementation Phase
- Start with KnowYourCore implementation (data models, business logic)
- Implement UI components in appropriate shell (KnowYourTeam/KnowYourFriends)
- Write unit tests alongside implementation
- Build and test frequently

### 3. Completion Phase
- Run full test suite
- Perform build verification
- Code review (if working in team)
- Commit and push with meaningful message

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
- `test(core): add unit tests for EventService`
- `refactor(ui): extract PersonCard component for reusability`

## Architecture Decisions

### Why Modular Architecture?
1. **Separation of Concerns**: Core logic separated from UI
2. **Reusability**: Shared code between Team and Friends versions
3. **Testability**: Easier to unit test business logic
4. **Maintainability**: Smaller, focused modules
5. **Future Expansion**: Easy to add new product variants

### Technology Choices
- **SwiftUI**: Modern, declarative UI framework
- **Core Data + CloudKit**: Robust local storage with cloud sync
- **Combine**: Reactive programming for data flow
- **Swift Concurrency**: Modern async/await patterns
- **XCTest**: Comprehensive testing framework

---

*This document should be updated as the project evolves and new patterns or requirements emerge.*