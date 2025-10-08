# Comprehensive UI Refactoring Plan (v2)

This plan outlines a holistic refactoring of the application's UI to create a consistent "Liquid Glass" aesthetic, while maximizing the use of standard, idiomatic SwiftUI components for better performance, accessibility, and maintainability. It incorporates feedback to review and refactor `MenuBarContent`, `PersonProfileView`, and `TeamGridView` alongside the original targets.

## Liquid Glass Compliance Notes
- **Material Usage**: Always use pure system materials (`.ultraThinMaterial`, `.regularMaterial`) without `.opacity()` modifiers to ensure App Store review compliance.
- **Depth Effects**: Apply gradients and overlays on colors, not materials, to achieve visual depth.
- **Testing**: Verify on devices/simulators for rendering artifacts; screenshots may hide issues like border fuzziness.
- **Key Learning**: From add button implementation - opacity on materials causes fuzziness; use pure materials + color overlays for crisp, compliant results.

## Phase 1: Foundational Styling Components

First, we will create a centralized set of reusable styling components.

- [x] **Create `GlassCardBackground` Style:**
    -   Create a `ViewModifier` or `View.background()` extension that applies the core "Liquid Glass" card aesthetic: `.cardMaterial()`, a consistent corner radius, and the subtle gradient stroke. This will be the building block for all card-like interfaces.

- [x] **Create `SectionHeader` View:**
    -   Extract the `sectionHeader` from `PersonProfileView` into a reusable `View`. It will take a `title` and be used to style headers in `Form`, `List`, and custom `ScrollView` layouts.

- [x] **Create `FloatingToolbar` View:**
    -   Create a reusable view that replicates the floating, capsule-shaped toolbar from `PersonProfileView`. It will accept a `@ViewBuilder` for its content, allowing us to place any combination of buttons within it.

## Phase 2: Refactor `MenuBarContent` for Native macOS Feel (COMPLETED)

## Profile View Layout Unification (COMPLETED)

Successfully eliminated layout inconsistency between menubar and person card profile access by consolidating navigation patterns:

- **Navigation Consolidation**: Removed sheet-based profile presentation from TeamGridView, ensuring all profile access uses unified `navigationDestination` pattern
- **Responsive Enhancement**: Improved `shouldUseTwoColumnLayout` with content-aware breakpoints (720px minimum for comfortable two-column layout)
- **Code Cleanup**: Simplified navigation state management with binding-based person selection

**Result**: All profile access now provides consistent responsive layout behavior across platforms, with better space utilization and improved user experience consistency.

## macOS Menubar Stability (ESTABLISHED)

The macOS menubar implementation is working as expected and should not be changed unless there is specific instruction to do so.

**Current Implementation:**
- Simple text-based buttons: "Add Person…", "Add Team…", "Quit KnowYourTeam"
- Recent people display with profile images and titles
- Clean, minimal design following Apple's menubar conventions

**Stability Requirements:**
- Any changes to menubar appearance, functionality, or behavior require explicit approval
- Consider adding snapshot tests to prevent accidental UI changes
- Maintains current simple, functional design without unnecessary complexity

**Result**: Stable, working menubar that provides essential quick-access functionality without visual clutter.

## Window Toolbar Done/Edit Actions (COMPLETED)

Moved Done/Edit buttons from content overlay to proper window toolbar placement:

- **Toolbar Integration**: Replaced floating overlay with standard `.confirmationAction` and `.cancellationAction` toolbar items
- **Window Titlebar**: Buttons now appear in the window's titlebar area alongside 'KnowYourTeam' title
- **macOS Native**: Follows macOS HIG for window toolbar actions instead of content overlays
- **Cross-Platform**: iOS maintains existing toolbar buttons while macOS uses native window toolbar

**Result**: Provides expected macOS behavior where primary actions appear in window chrome, not content area.

The goal was to create a native-feeling macOS menubar extra with proper structure and functionality.

- [x] **Adopt Clean VStack Structure:**
    -   Use `VStack` with `Button`s styled with `.buttonStyle(.plain)` for native text appearance.
    -   "Recent People" section displays profile images, names, and titles in a clean layout.
    -   Use `Divider()` between logical groups of actions.

- [x] **Implement Quick Add Functionality:**
    -   Add "Add Person" and "Add Team" buttons that open sheets in the main app window.
    -   Include color selection for team creation with visual picker.
    -   Use notification-based communication between menubar and main app.

- [x] **Add Profile Navigation:**
    -   Clicking recent people opens `PersonProfileView` via notifications.
    -   Maintains app navigation state and provides direct access to detailed views.
    -   Actions like "Add Person…", "Open KnowYourTeam", and "Quit" should be standard `Button`s within the `Menu`.

- [ ] **Leverage System Icons and Keyboard Shortcuts:**
    -   Where appropriate, add `Image(systemName:)` to the menu items.
    -   Assign standard keyboard shortcuts using `.keyboardShortcut()`, for example, for "Add Person" (`.keyboardShortcut("n", modifiers: .command)`).

## Phase 3: Refactor `PersonProfileView` with Standard Components

Instead of a fully custom layout, we will refactor this view to use a styled `Form` or `List`, which is more idiomatic for displaying and editing detailed information.

- [ ] **Replace Custom Tab Bar with `Picker`:**
    -   The custom tab bar at the top should be replaced with a SwiftUI `Picker`.
    -   Style the picker using `.pickerStyle(.segmented)` or a custom style to achieve the desired visual effect while retaining the accessibility benefits of a standard control.

- [ ] **Migrate Content Sections to a `Form`:**
    -   The main `ScrollView` and `VStack` containing the profile details should be replaced with a `Form`.
    -   Each tab's content (Overview, Relationships, etc.) will be a `Section` within the `Form`.
    -   Use the reusable `SectionHeader` view for the section headers.

- [ ] **Style Read-Only and Edit States:**
    -   **Read-Only:** Display information using standard `Text` views within the `Form` sections. Apply the `GlassCardBackground` to rows or sections to achieve the card-like appearance.
    -   **Editing:** When in edit mode, the `Form` will naturally display `TextField`, `DatePicker`, and other controls. This aligns perfectly with SwiftUI's intended use. The validation banners and other UI elements will fit naturally within this structure.

- [ ] **Standardize Toolbar:**
    -   Use the new `FloatingToolbar` component to house the "Done", "Edit", "Cancel", and "Save" buttons, ensuring it's presented as an overlay.

## Phase 4: Refactor `TeamGridView` for Visual Consistency

This view already uses `LazyVGrid`, which is great. The focus here is on standardizing the surrounding chrome and background.

- [ ] **Standardize the Background:**
    -   Ensure the `ZStack` and background match the pattern used in the refactored `PersonProfileView` and other sheets. The `ScrollView` should use `.scrollContentBackground(.hidden)`.

- [ ] **Refine the `TeamPillView` Bar:**
    -   The horizontal `ScrollView` of `TeamPillView`s is a custom component. Ensure its background material and styling are consistent with the `FloatingToolbar`.

- [ ] **Style `PersonCard`:**
    -   The `PersonCard` view is the item within the grid. Apply the `GlassCardBackground` style to it so that each card in the grid has the exact same visual treatment as cards in `PersonProfileView` or `SettingsView`.

- [ ] **Standardize Toolbar and Menus:**
    -   Replace the custom `LiquidGlassMenuButton` and `LiquidGlassButton` with standard SwiftUI `Menu` and `Button` components placed in the `.toolbar`. They can be styled to fit the aesthetic without being custom types. This improves accessibility and predictability.

## Phase 5: Refactor `SettingsView` and `TeamManagementSheet`

With the foundational components and patterns established, these views can be updated efficiently.

- [ ] **Refactor `SettingsView`:**
    -   Convert the view to use a `Form`.
    -   Apply the `ZStack` background and `.scrollContentBackground(.hidden)` pattern.
    -   Use the `SectionHeader` for section titles.
    -   Use the `FloatingToolbar` for the "Done" button.

- [ ] **Refactor `TeamManagementSheet`:**
    -   Convert the view to use a `List` with `.listStyle(.plain)`.
    -   Apply the `ZStack` background and `.scrollContentBackground(.hidden)`.
    -   Modify `TeamRowView` so that its content is wrapped in the `GlassCardBackground`, and apply `.listRowBackground(Color.clear)` in the `List` to create the floating card effect.
    -   Use the `FloatingToolbar` for the "Done" and "Add Team" buttons.
    -   Refactor the modal `EditTeamView` to be a styled `Form`, removing the old `Form` and rebuilding its content with `Section`s and `SectionHeader`s to match the editing UI of `PersonProfileView`.