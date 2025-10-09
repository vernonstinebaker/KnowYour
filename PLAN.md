### Implementation Plan for TeamManagementView

This plan creates a new `TeamManagementView` as a standalone, full-screen view (replacing the current sheet-based `TeamManagementSheet` and section-based `TeamManagementSection`) while preserving the existing code for rollback. The design will adapt to platform/screen size:
- **macOS/iPadOS**: Left/right layout (e.g., member cards/photo/name/title on left, details/actions on right) using `ViewThatFits` for responsive fallback to stacked if needed.
- **iOS (iPhone)**: Scrolling two-column layout mirroring `PersonProfileView`'s `twoColumnLayout` for consistency.
- **Simplifications**: Condense member cards to photo/name/title (left-right alignment), omit skills/chat/more items to reduce clutter; focus on core team info, membership actions (add/remove), and search/filter.
- **Design Principles**: Follow Liquid Glass (pure materials, no opacity on materials, semantic tokens from `DesignTokens`), HIG scannability, accessibility (Dynamic Type, VoiceOver, reduceMotion), and cross-platform consistency. Use MVVM patterns from `PersonProfileView` (e.g., `@StateObject` for services, `@Bindable` for drafts).
- **Rollback Strategy**: Implement without modifying existing files; test in isolation via temporary navigation; only delete old files after confirmation.
- **Dependencies**: Relies on existing `TeamService`, `PersonService`, models (`Team`, `Person`), and styles (`DesignTokens`, `GlassCapsuleStyle`). No new dependencies.
- **Tools Usage**: Use `read`/`grep`/`glob` for analysis; `edit` for creation (new file only); `bash` for builds/tests; `todowrite` for task tracking if multi-step.
- **Success Criteria**: Builds succeed on iOS/macOS; tests pass (unit/snapshot/UI); visual consistency with `PersonProfileView`; no regressions in team CRUD.

#### Phase 1: Preparation and Analysis [ ] 
- [ ] **Step 1.1**: Read and analyze reference files to understand structure and patterns.
  - Use `read` on `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam/KnowYourTeam/Views/PersonProfileView.swift` (full file, offset=0, limit=2000) to extract layout patterns: `twoColumnLayout`, `ViewThatFits` usage, responsive breakpoints (e.g., 720pt for columns), `@Environment(\.horizontalSizeClass)`, `@Environment(\.dynamicTypeSize)`, and navigation (e.g., `NavigationStack`, `navigationDestination`).
  - Use `read` on `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam/KnowYourTeam/Views/TeamManagementSheet.swift` (full file) and `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam/KnowYourTeam/Views/TeamManagementSection.swift` (full file) to document current functionality: team list display, member add/remove, search, inline actions (edit/delete), accessibility IDs (e.g., `team.row.edit.<teamID>`).
  - Use `grep` with pattern `"TeamManagement"` on path `/Volumes/X9Pro/Local/Programming/Swift/KnowYour` to find all usages/integrations (e.g., in `TeamGridView`, `ContentView`); note entry points (e.g., sheets presented from toolbar).
  - Use `glob` with pattern `"**/Team*.swift"` on path `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam` to list related files (e.g., `TeamPillView.swift` for card inspiration).
  - Output: Create a mental/internal summary of key patterns (e.g., "PersonProfileView uses HStack for left/right with .frame(minWidth: 720) fallback to VStack").
- [ ] **Step 1.2**: Review design tokens and services.
  - Use `read` on `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourCore/KnowYourCore/Styles.swift` (offset=0, limit=500) to confirm available tokens: `DesignTokens.Spacing` (e.g., `m` for HStack spacing), `DesignTokens.Typography` (e.g., `.headline` for titles), `DesignTokens.CornerRadius.card` for member cards, materials (`.regularMaterial`, `.toolbarMaterial()`).
  - Use `read` on `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourCore/KnowYourCore/Services/TeamService.swift` (full file) to verify APIs: `addTeam(_:)`, `deleteTeam(id:)`, `addPerson(to:teamId:)`, `removePerson(from:teamId:)`, `teams` publisher.
  - Use `grep` with pattern `"Team.*View"` on path `/Volumes/X9Pro/Local/Programming/Swift/KnowYour` to ensure no naming conflicts.
  - Output: List required tokens/services (e.g., "Use TeamService for CRUD; inject via @StateObject").
- [ ] **Step 1.3**: Define requirements and wireframes (text-based).
  - Document layout: Top toolbar (search, add member button, back/done); main content: `ViewThatFits { leftColumn (member cards: photo + HStack(name/title)) rightColumn (team details: name, color picker, member list with add/remove) } fallback: VStack (scrolling two-column like PersonProfileView)`.
  - Accessibility: IDs like `team.management.members.<id>`, VoiceOver labels for cards/actions; support `@Environment(\.accessibilityReduceMotion)`.
  - States: Loading (via `@State private var isLoading`), empty state (use `EmptyStateViews` with "No teams" icon/message), error handling (ValidationBanner).
  - Interactions: Tap card to select/highlight; swipe/delete for remove; search filters members.
  - Output: Internal text wireframe (e.g., "HStack { VStack(alignment: .leading) { ForEach(members) { MemberCard(...) } } VStack { TeamDetailsView(...) } }").

#### Phase 2: File Creation and Basic Structure [ ]
- [ ] **Step 2.1**: Create the new view file.
  - Use `edit` to create `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam/KnowYourTeam/Views/TeamManagementView.swift` with initial boilerplate: Import necessary modules (`SwiftUI`, `KnowYourCore`); define struct `TeamManagementView: View`; add `@StateObject private var teamService = TeamService.shared`; add `@Environment(\.dismiss)` for navigation; basic body: `NavigationStack { Text("Team Management Placeholder") }`.
  - Verify with `bash` command: `cd /Volumes/X9Pro/Local/Programming/Swift/KnowYour && xcodebuild -workspace KnowYour.xcworkspace -scheme KnowYourTeam -destination 'platform=iOS Simulator,name=iPhone 15' build` (expect success, no errors).
- [ ] **Step 2.2**: Implement navigation and environment setup.
  - Use `edit` to add: `@Environment(\.horizontalSizeClass) private var horizontalSizeClass`; `@Environment(\.dynamicTypeSize) private var dynamicTypeSize`; `@Environment(\.accessibilityReduceMotion) private var reduceMotion`; `@Environment(\.colorScheme) private var colorScheme`.
  - Add toolbar: `.navigationTitle("Team Management")`; `.navigationBarTitleDisplayMode(.large)`; toolbar with search field (`.searchable(text: $searchText)`), add button (`.toolbar { Button("Add Member") { /* TODO */ } }`).
  - Add state vars: `@State private var selectedTeam: Team?`; `@State private var searchText = ""`; `@State private var showingAddMember = false`.
  - Output: Basic scaffold compiles; test with `bash` build command above.

#### Phase 3: Layout Implementation [ ]
- [ ] **Step 3.1**: Implement adaptive layout core.
  - Use `edit` to add main body structure: `ScrollView { ViewThatFits(in: .horizontal) { if horizontalSizeClass == .regular { leftRightLayout } else { scrollingLayout } } }`.
  - Define `leftRightLayout`: `HStack(spacing: DesignTokens.Spacing.l) { memberCardsColumn .frame(minWidth: 400) teamDetailsColumn .frame(minWidth: 300) }`.
  - Define `scrollingLayout`: Mirror `PersonProfileView.twoColumnLayout` – `VStack(alignment: .leading, spacing: DesignTokens.Spacing.l) { memberCardsSection teamDetailsSection }` with internal `HStack` for card rows if space allows.
  - Use tokens: Spacing `l` for sections, `m` for internal; corner radius `card` for containers.
  - Verify: Build and manual inspection (no runtime errors).
- [ ] **Step 3.2**: Implement member cards (simplified).
  - Use `edit` to create subview `MemberCard(person: Person, isSelected: Bool, onTap: () -> Void)`: `HStack(spacing: DesignTokens.Spacing.m) { ProfileImageView(image: person.profileImage, size: 60) .clipShape(Circle()) VStack(alignment: .leading) { Text(person.firstName + " " + person.lastName) .font(DesignTokens.Typography.headline) Text(person.title ?? "") .font(DesignTokens.Typography.subheadline) .foregroundStyle(.secondary) } if isSelected { Image.safeSystemName("checkmark.circle.fill") .foregroundStyle(.accent) } } .padding() .background(.regularMaterial) .clipShape(RoundedRectangle(cornerRadius: DesignTokens.CornerRadius.card)) .onTapGesture { onTap() }`.
  - In main view: `@State private var selectedMember: Person?`; `ForEach(filteredMembers) { member in MemberCard(person: member, isSelected: member.id == selectedMember?.id, onTap: { selectedMember = member }) }`.
  - Accessibility: `.accessibilityIdentifier("team.management.member.\(member.id)")`; `.accessibilityLabel(Text("\(member.name), \(member.title ?? "No title")"))`.
  - Filter: `let filteredMembers = teamService.members(for: selectedTeam).filter { $0.name.localizedCaseInsensitiveContains(searchText) }`.
- [ ] **Step 3.3**: Implement team details/actions.
  - Use `edit` to create `TeamDetailsView(team: Team, onUpdate: (Team) -> Void)`: `VStack(alignment: .leading, spacing: DesignTokens.Spacing.m) { Text("Team Name").font(DesignTokens.Typography.title2) TextField("Enter team name", text: $teamName) .textFieldStyle(.roundedBorder) ColorPicker("Team Color", selection: $teamColor) HStack { Button("Add Member") { showingAddMember = true } Button("Remove Selected") { if let member = selectedMember { teamService.remove(person: member, from: team) } } .disabled(selectedMember == nil) } }`.
  - Integrate: Pass bindings from main view; use `@Bindable var team = selectedTeam`.
  - Actions: Wire to `teamService.addPerson(...)` / `removePerson(...)`; handle errors with `ValidationBanner`.
  - Empty state: If no members, show `EmptyStateViews` with icon "person.3", title "No Members", message "Add your first team member".

#### Phase 4: Enhancements and Polish [ ]
- [ ] **Step 4.1**: Add animations and accessibility.
  - Use `edit` to wrap transitions: `.animation(reduceMotion ? nil : .easeInOut(duration: DesignTokens.Animation.standard), value: selectedMember)` for card selection.
  - Add reduceMotion checks: Disable hovers/animations if true.
  - Dynamic Type: Use `scaledSystem` in fonts (pass `dynamicTypeSize`).
  - High contrast: Use `.differentiateWithoutColor` with checkmarks for selection.
- [ ] **Step 4.2**: Search and filtering.
  - Use `edit` to implement `@State private var searchText = ""`; filter logic in computed property `var filteredTeams: [Team] { teamService.teams.filter { $0.name.contains(searchText) } }`; apply to members similarly.
  - Add debounce if needed (via `Task { await Task.sleep(300ms); filter() }` on text change).
- [ ] **Step 4.3**: Error handling and loading.
  - Use `edit` to add `@State private var errorMessages: [String] = []`; show `ValidationBanner(messages: errorMessages, severity: .error)` if non-empty.
  - Loading: `@State private var isLoading = true`; `ProgressView()` if true; set false after `teamService.teams` loads.

#### Phase 5: Testing [ ]
- [ ] **Step 5.1**: Unit tests.
  - Use `edit` to create `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeamTests/TeamManagementViewTests.swift`: Test layout adaptation (`XCTAssert` for column count via mock environment), member filtering, add/remove actions (mock `TeamService`).
  - Run: `bash` with `xcodebuild test ... -only-testing:KnowYourTeamTests/TeamManagementViewTests`.
- [ ] **Step 5.2**: Snapshot/UI tests.
  - Use `edit` to add to existing `TeamManagementSheetSnapshotTests.swift` or create new: Test macOS left/right, iOS scrolling, empty state, selected card.
  - Use `AccessibilityProbe` for ID/label verification.
  - Run: `bash` with `xcodebuild test ... -only-testing:KnowYourTeamUITests` (iOS simulator); manual macOS run if needed.
- [ ] **Step 5.3**: Integration tests.
  - Temporarily integrate (see Phase 6); test full flow: Navigate to view, add/remove member, search, dismiss.
  - Verify no crashes; performance <100ms render.

#### Phase 6: Temporary Integration and Verification [ ]
- [ ] **Step 6.1**: Hook up for testing.
  - Use `edit` on `/Volumes/X9Pro/Local/Programming/Swift/KnowYour/KnowYourTeam/KnowYourTeam/Views/TeamGridView.swift`: Add temporary button/sheet: `Sheet(isPresented: $showingTeamManagement) { TeamManagementView() }`; trigger from toolbar (e.g., "Manage Teams").
  - Build/test: Run app simulator; verify layout adapts (resize window for macOS, rotate for iPad).
- [ ] **Step 6.2**: Cross-platform verification.
  - Test on iOS (iPhone/iPad simulators): Scrolling layout, touch interactions.
  - Test on macOS: Left/right layout, keyboard search, hover states.
  - Check Liquid Glass: Pure materials, token usage (run `bash` with `./audit_tokens.sh` if exists).
  - Accessibility: Enable VoiceOver/Dynamic Type; verify navigation.

#### Phase 7: Confirmation and Cleanup [ ]
- [ ] **Step 7.1**: User confirmation.
  - Present prototype; gather feedback on layout/simplifications.
  - If approved: Proceed to replace; else, revert integration (remove temporary sheet/button).
- [ ] **Step 7.2**: Replace old components.
  - Use `edit` to update entry points (e.g., `TeamGridView`): Replace `TeamManagementSheet` presentation with `NavigationLink(value: "teamManagement") { ... }` and `navigationDestination(for: String.self) { if $0 == "teamManagement" { TeamManagementView() } }`.
  - Delete old files: `bash` with `rm TeamManagementSheet.swift TeamManagementSection.swift` (after git commit of new view).
  - Update tests: Migrate/expand from old snapshot tests to new view.
- [ ] **Step 7.3**: Final commit and docs.
  - Use `bash` git status/diff/add/commit with message "feat(team): implement TeamManagementView with adaptive layout".
  - Update AGENTS.md: Add entry "**2025-10-09 (CN)**: **TeamManagementView Implementation Complete** – ... [details]".
  - Run full build/test suite: `xcodebuild build test` for both schemes.

**Estimated Effort**: 4-6 hours (analysis 1h, implementation 2h, testing 1-2h, integration 1h). If session breaks, resume by re-running Phase 1 reads and verifying git state (`git status`). All steps are self-contained; use `todowrite` for in-session tracking if needed.