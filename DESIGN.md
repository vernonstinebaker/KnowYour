# Design System — KnowYourTeam

## Visual Identity
KnowYourTeam uses a calm, translucent **Liquid Glass** aesthetic inspired by native Apple productivity apps across macOS, iOS, and iPadOS. The focus is on people — crisp avatars, generous breathing room, and legible hierarchy in both Light and Dark appearances without neon tropes or visual clutter.

- **App Icon:** Deep indigo-to-cerulean-to-teal diagonal gradient with three interlocked frosted-glass medallions representing a close team/circle of friends and a warm amber-coral nexus spark symbolizing remembrance and care. Light, Dark, and Tinted variants live in `KnowYourTeam/KnowYourTeam/Assets.xcassets/AppIcon.appiconset/` with master artwork exported at `docs/assets/AppIcon-1024.png`.

## Color & Contrast
- **System-adaptive backgrounds:** `Color(nsColor: .windowBackgroundColor)` (macOS Settings shell) and `Color(.systemGroupedBackground)` (iOS/iPadOS).
- **Semantic materials:** `.ultraThinMaterial`, `.thinMaterial`, and `.regularMaterial` with subtle dual hairline strokes (`white.opacity(0.10)` and `primary.opacity(0.06)`–`0.08`). Never apply `.opacity()` directly to materials.
- **Reduce Transparency fallbacks:** `GlassSurface`, `InputSurface`, `GlassCapsuleStyle`, and `LiquidGlassSheetBackground` switch cleanly to solid semantic background fills when `accessibilityReduceTransparency` is enabled.
- **Team pills:** Selected pills fill with the team's color gradient and crisp white text; unselected pills sit on `.thinMaterial` with a subtle team-tinted border and primary text for reliable contrast in both Light and Dark appearances.
- **Card placeholders:** People without photos render a soft accent gradient card with centered rounded initials (`person.initials`) instead of low-contrast gray silhouettes.

## Typography & Numerals
- Semantic system styles (`DesignTokens.Typography.*`) supporting Dynamic Type across all screens.
- Rounded semibold display titles in macOS Settings headers (`21pt`) and section labels (`10pt` bold uppercase, `0.55` tracking).
- **Tabular numerals:** `.monospacedDigit()` on all analytics metrics, member counts, tenure figures, and build/version numbers so updates never shift layout.
- Version string displays all three fleet fields in Settings → About: `YYYY.M.D (YYYYMMDDNN, shortHash)`, selectable and monospaced.

## Layout & Navigation
- **People Grid (`TeamGridView`):** 2-column grid on compact iPhone (`186pt` cards), generous adaptive grid on iPad (`180pt` min) and macOS (`184pt` cards), horizontal team filter pills pinned in a top safe-area inset (no redundant inner dot on selected pills), soft bottom scroll edge effect on iOS 26+, searchable by name/title, floating `+` menu, and contextual selection toolbar.
- **Person Profile (`PersonProfileView`):** Adaptive two-column layout (`≥760pt` or regular horizontal size class) with a trailing `Divider()`, assigned team color pills, and at-a-glance facts sidebar; single-column hero + horizontally scrollable pill tab strip (`ScrollViewReader`) on compact iPhone widths so labels never truncate. Interests render via a custom `FlowLayout` so pills never break mid-word. Primary actions (Share, Edit) sit trailing; Cancel/Save replace them while editing.
- **Team Management (`TeamManagementView`):** `NavigationSplitView` on macOS/iPad with member counts, 2-line descriptions, Add Team / Archived Teams controls in the sidebar, and an anchored `.bar` footer for member creation/selection; stack navigation on iPhone.
- **macOS Settings (`SettingsView`):** Ported `llmchat-mac-settings-ui` shell — fixed `210pt` sidebar with sliding `matchedGeometryEffect` selection highlight, full-bleed `SettingsHeader`, `SettingsSectionCard`, `SettingsSubsection`, `InsightStatCard`, and `TagBadge`. Quiet Hours uses a labeled **Add Quiet Hours** button beneath the list, a single shared Add/Edit sheet dialog, and visible pencil/trash actions per row.
- **iOS/iPadOS Settings:** Native grouped `Form` sharing the same Quiet Hours Add/Edit sheet (2-row `QuietHoursRow` layout so timestamps never truncate), `.labelsHidden()` category lead-time pickers, notification permission feedback alerts, clean two-line Version readout, and conditional `Done` button only when presented as a sheet.
- **Menu Bar Extra (macOS):** Quick access to recent people, Add Person, Add Team, Manage Teams, Settings, and Quit with explicit `WindowGroup(id: "main")` activation and hover-highlighted action rows.
- **First-Launch Empty State:** Unified `CombinedEmptyStateComponent` welcome screen offering primary **Add First Person** and secondary **Create a Team** actions rather than stacked duplicate empty states.

## Motion & Accessibility
- Subtle spring and ease-out transitions respecting `@Environment(\.accessibilityReduceMotion)`.
- Full VoiceOver labels, values, hints, and stable `accessibilityIdentifier` values across controls, rows, and empty states.
- Keyboard shortcuts on macOS: `⌘N` (New Person), `⇧⌘N` (New Team), `⇧⌘T` (Manage Teams), `Esc` (dismiss Settings).
- Empty states use unified `EmptyStateComponent` / `SettingsEmptyState` with actionable primary buttons.
