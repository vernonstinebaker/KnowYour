# UI Enhancement Guide: Adopting Apple Liquid Glass in KnowYourTeam

## Executive Summary

Liquid Glass is Apple’s dynamic, system-provided material that adapts to context, motion, and accessibility. Most adoption comes “for free” when you use standard SwiftUI/UIKit/AppKit components. This guide consolidates Apple’s latest guidance and maps it to our codebase so we:
- Let the system apply Liquid Glass wherever possible
- Apply custom effects sparingly and correctly (GlassEffectContainer, glassEffect)
- Keep accessibility, performance, and legibility first
- Use tokenization (DesignTokens) to maintain consistency and enable future theming

References
- Landmarks: Building an app with Liquid Glass (Apple)
- Adopting Liquid Glass (Apple)


## Apple Principles That Matter Most (Practical Summary)

- System-first adoption: Standard components (bars, sheets, popovers, controls, split views) automatically adopt Liquid Glass and adapt to overlap/focus states. Prefer these before custom implementations.
- Minimize custom backgrounds in navigation/control layers: Custom backgrounds can interfere with Liquid Glass and scroll-edge effects. Audit toolbars, tab bars, split views, sheets, and popovers for custom backgrounds and remove them unless there’s a strong, documented need.
- Accessibility-aware by default: Test Reduce Transparency, Increase Contrast, Reduce Motion, and Dynamic Type. Standard components adapt automatically; custom elements must provide solid fallbacks.
- Use custom Liquid Glass effects sparingly: When needed, combine with GlassEffectContainer and use glassEffect(_:in:) and glassEffectID(_:in:) for smooth morphing and better performance. Avoid blanketing the UI with multiple custom glass layers.
- Clear navigation hierarchy: Keep a distinct functional Liquid Glass layer (navigation) above content. Use NavigationSplitView, sidebars, and inspectors; extend content under sidebars with backgroundExtensionEffect(_:) for immersive hero imagery.
- Platform behaviors: Toolbars/grouping, menus with icons, window corner radii, half-sheet insets, action sheets anchored to source, and continuous window resizing are now standard. Prefer the system APIs and behaviors over custom recreations.
- App icons: Built with layered design in Icon Composer (light/dark/clear/tinted variants). Let the system handle reflection/refraction/highlights.


## Key Adoption Techniques and APIs

- Background extension effect: Apply backgroundExtensionEffect(_:) to hero/feature images so they visually extend/blur beneath sidebars/inspectors without actually placing content under them.
- Extend horizontal scrolling under sidebars: Align horizontally scrolling lists to container edges so content scrolls beneath a sidebar/inspector.
- Toolbars and grouping: The system applies Liquid Glass automatically. Group related items (consistent groupings across platforms); avoid custom backgrounds; prefer standard icons, and ensure every icon has an accessibility label.
- Custom glass and animation: Wrap related elements in GlassEffectContainer. Use glassEffect(_:in:) to opt into Liquid Glass for custom surfaces, and glassEffectID(_:in:) to enable fluid morphing between states.
- Sheets, popovers, action sheets: Prefer system materials (.presentationBackground where appropriate). Remove custom visual-effect backgrounds. Anchor action sheets to the invoking control (source view/item) instead of bottom-edge origins.
- Controls and layout: Adopt updated control sizes/shapes (including extra-large sizes as needed), avoid crowding or overlapping Liquid Glass surfaces, and use the scroll-edge effect to preserve legibility when content scrolls beneath bars.
- Split views and resizing: Use system split views for sidebars/inspectors and support continuous window resizing with safe areas.
- Lists/forms/search: Prefer modern List metrics and grouped Form, use title-style capitalization for section headers, follow platform search conventions (including semantic search tabs). 
- Compatibility: If shipping with the latest SDK while preserving a previous visual baseline, consider the UIDesignRequiresCompatibility Info key.


## Tokenized Liquid Glass: Policy Layer (Not a Replacement)

Tokenization doesn’t replace Apple’s materials; it standardizes our usage and policy:
- Semantic tokens: Express intent (toolbar/background/interactive) rather than raw opacities.
- Single point of tuning: Adjust tokens (e.g., toolbar opacity for wallpaper legibility) instead of per-view tweaks.
- Accessibility guardrails: Central caps (e.g., white stroke ≤ 0.30) and documented constraints reduce drift.
- Cross-product coherence: Shared tokens in KnowYourCore align KnowYourTeam now and future variants.
- Theming seam: Tokens provide an insertion point for future theme profiles without refactoring call sites.

Guidelines
- Use system materials/colors (ultraThin/thin/regular, .primary/.secondary, system backgrounds) as the base.
- Centralize intensity via tokens; avoid ad‑hoc per-view opacity tweaks.
- Permitted custom composition: base material + optional subtle gradient + ≤0.5pt stroke (white overlay ≤0.30), governed by tokens.
- Accessibility integration is mandatory: Reduce Transparency → solid fallback; Reduce Motion → simplified transitions; Increase Contrast → reduce decorative overlays; Dynamic Type → avoid fixed-height glass containers.


## KnowYourTeam Compliance Assessment

Current strengths
- System materials in wide use; strong foundation.
- DesignTokens in KnowYourCore enforces consistency and guardrails.
- Custom surfaces (e.g., GlassCapsuleStyle, LiquidGlassSheetBackground) already constrained by stroke and opacity caps.

Gaps to address
- Background extension effect is not yet applied to hero imagery (profile header).
- Horizontal scroll under sidebar not consistently used where it could add immersion.
- Toolbars/popovers/sheets need an audit to ensure we’re not layering custom backgrounds over system surfaces.
- Menus/toolbars: ensure grouping, standard icons, and accessibility labels across platforms; avoid mixing text/icons across a shared background.
- Reduce Transparency/Increase Contrast/Reduce Motion fallbacks for custom compositions should be explicitly documented and verified.
- Action sheets/sheets anchoring and inset behaviors should be preferred over custom positions/backgrounds.
- Consider tab bar minimization behavior on iOS where appropriate.


## Concrete Adoption Plan (Code-Targeted)

Phase 1 — System alignment and guardrails
- Toolbars/menus
  - Group related toolbar items consistently across iOS/macOS; ensure every icon has an accessibility label.
  - Remove any custom toolbar background overlays that compete with the system’s Liquid Glass and scroll-edge effect.
  - Audit menu items; prefer standard selectors so the system provides standard icons automatically. Align top contextual menu actions with swipe actions.
  - Hide whole toolbar items when needed (not only the internal view) to avoid empty shells.
- Sheets/popovers/action sheets
  - Prefer system backgrounds and .presentationBackground materials; remove custom visual-effect backgrounds in popovers.
  - Anchor action sheets to the invoking control.
  - Check sheet edge content for rounded corners/insets; ensure peeking content looks correct when half-sheet is inset.
- Accessibility policy for custom surfaces
  - Reduce Transparency → use Color(.systemBackground) or equivalent solid fallback; disable decorative gradients.
  - Increase Contrast → prefer system text colors; reduce decorative overlays.
  - Reduce Motion → replace complex morphing with minimal opacity/scale transitions; still use GlassEffectContainer for combined elements.
  - Dynamic Type → verify no clipping inside glass containers; respect large accessibility sizes.

Phase 2 — Navigation and content immersion
- PersonProfileView hero/header
  - Apply backgroundExtensionEffect(_:) to the header image region on iPad/macOS to extend beneath sidebar/inspector for an edge‑to‑edge feel.
- Horizontal scrolls
  - Where horizontal lists exist or are introduced (e.g., pill rows, galleries), align to container edges so scrolling extends under sidebars/inspectors.
- Split view & safe areas
  - Continue NavigationSplitView patterns; verify safe areas around sidebars/inspectors for proper peeking content.
- iOS tab bar minimization
  - Where a tab bar is present, evaluate opt-in to minimize on scroll to elevate underlying content.

Phase 3 — Custom Liquid Glass boundaries and performance
- Use custom glass effects sparingly; when necessary:
  - Wrap combined elements in GlassEffectContainer.
  - Apply glassEffect(_:in:) to the right element; assign glassEffectID(_:in:) for morph transitions.
  - Keep to the managed composition: base material + optional subtle gradient + ≤0.5pt stroke (white ≤ 0.30), all driven by tokens.
  - Profile for overdraw and animation cost; prefer fewer layers and reuse containers.

Phase 4 — App icon and platform polish
- Icon Composer
  - Prepare a layered icon (foreground/middle/background) and preview light/dark/clear/tinted variants. Let the system provide highlights/refractions.
- Platform checks
  - tvOS: adopt focus APIs; apply Liquid Glass to custom controls on focus only on supported hardware.
  - watchOS: adopt standard toolbar/button styles; expect minimal code changes.
- Compatibility
  - If needed, add UIDesignRequiresCompatibility to preserve older visual baselines while building on the latest SDK.


## Managed Composition Guardrails (Exceptions Only)

Use a managed composition only when a single system material surface isn’t sufficient to meet a functional/legibility need. Constrain as follows:
- 1 base system material (ultraThin/thin/regular as appropriate)
- Optional 1 subtle gradient overlay for lighting
- Optional stroke ≤ 0.5pt with white overlay ≤ 0.30
- No stacking multiple material layers with differing opacities
- All intensity decisions centralized in tokens with rationale and tests
- Respect accessibility settings (reduceTransparency, reduceMotion, increaseContrast, Dynamic Type)


## Menus and Toolbars: Detailed Guidance

- Grouping: Group related actions and keep placement consistent across platforms; use fixed spacers only where needed to separate groups that share a background.
- Icons: Prefer standard icons for common actions; ensure every icon has an accessibility label.
- Consistency: Don’t mix text and icons within a shared-background group.
- System effects: Avoid custom backgrounds; allow the system Liquid Glass and scroll-edge effect to manage contrast/legibility.
- Hiding: Hide the entire toolbar item rather than the internal view to avoid empty items.


## Windows, Sheets, and Popovers: Detailed Guidance

- Windows: Expect rounder corners and continuous resizing. Use layout guides and safe areas. Split views reflow content fluidly; prefer the system APIs.
- Sheets: Feature increased corner radius; half sheets are inset from display edges. When expanding to full height, the system increases opacity for focus. Check edge content inside/outside sheets for spacing.
- Popovers: Remove custom visual-effect backgrounds to maintain consistency with the system.
- Action sheets: Anchor to the invoking control (source view/item) for inline appearance and allow interaction with other parts of the UI when active.


## Controls, Lists, and Search: Detailed Guidance

- Controls: Updated shapes/sizes (including extra-large). Avoid hard-coding metrics; adopt system sizes. Be judicious with color; prefer system colors that adapt to light/dark.
- Spacing: Avoid overcrowding or layering multiple Liquid Glass elements; align control curvature with surrounding rounded elements.
- Scroll-edge effect: Register custom bars to participate in scroll-edge behavior if you create them; otherwise prefer system bars.
- Lists/Forms: Use modern List metrics and grouped Forms. Adopt title-style capitalization for section headers.
- Search: Follow platform search conventions. On iOS, verify the search field lifts correctly with the keyboard; for tab-based search, use semantic APIs so the system positions it at the trailing end.


## Accessibility & Testing Checklist

- Reduce Transparency: Verify solid fallback surfaces; confirm no information loss.
- Increase Contrast: Validate AA contrast; prefer system text colors; reduce decorative overlays.
- Dynamic Type: Validate at all sizes; avoid clipped content in glass containers.
- Reduce Motion: Ensure Liquid Glass transitions degrade to simple fades or minimal scale.
- VoiceOver/Voice Control: Provide labels and hints for all icons (especially toolbars/menus); verify navigation order.
- Scroll-edge effect: Confirm bars remain legible while content scrolls beneath.
- Performance: Profile overdraw and animations; use GlassEffectContainer for combined effects.
- Snapshots: Maintain textual snapshot/hash tests to guard view hierarchy and identifier drift.


## Implementation Roadmap (Doc-Driven)

Phase 1: System alignment and policy
- Remove custom backgrounds where system materials should be used (toolbars, sheets/popovers).
- Add explicit accessibility policy for custom surfaces (Reduce Transparency, Increase Contrast, Reduce Motion, Dynamic Type).
- Define where backgroundExtensionEffect(_:) and horizontal scroll extension apply.

Phase 2: Component and layout
- Document toolbar grouping and standard icon usage; ensure consistent grouping across platforms.
- Use split views for sidebars/inspector; verify safe areas; support continuous window resizing on macOS.
- Modernize lists/forms and adopt title-style capitalization for section headers.

Phase 3: Custom effect boundaries and performance
- Catalog all custom Liquid Glass compositions; align to managed composition guardrails.
- Introduce GlassEffectContainer + glassEffect/glassEffectID where justified; profile performance.

Phase 4: Icon and platform polish
- Prepare layered icon variants in Icon Composer.
- Capture platform-specific checks (tvOS focus, watchOS toolbars/buttons) as relevant to roadmap.


## Clarification: Tokens vs. Apple Defaults

We use Apple’s materials and colors directly; tokens don’t replace them. Tokens are our policy layer that:
- Encodes when/how strongly we apply materials for consistency and accessibility
- Centralizes adjustments for legibility across iOS/macOS
- Provides a seam for future theming without refactoring views

Prefer a single system material per surface. When a justified exception is needed, follow the managed composition guardrails and keep intensity choices in tokens, with rationale and tests.


## Project-Specific To‑Dos (Initial Set)

- PersonProfileView
  - Apply backgroundExtensionEffect(_:) to hero/header imagery on iPad/macOS.
  - Keep toolbar grouping consistent; ensure icons have accessibility labels; remove duplicate/competing background layers.
- TeamGridView and related lists
  - Evaluate any horizontal scrollers; align to container edges to extend under sidebars/inspectors on macOS/iPad.
- Sheets/Popovers/Action Sheets
  - Swap any custom visual-effect backgrounds for system presentations; ensure anchored action sheets.
- Accessibility fallbacks
  - Implement Reduce Transparency/Increase Contrast/Reduce Motion fallbacks in custom compositions via tokens.
- Snapshot/Hash harness
  - Maintain snapshot tests for profile tabs and share views to detect hierarchy/identifier drift as Liquid Glass adoption evolves.
- Icon Composer
  - Initiate layered icon exploration (light/dark/clear/tinted) and preview with specular highlights.
- Compatibility
  - Decide whether to set UIDesignRequiresCompatibility for near-term releases if visual stability is desired while building with latest SDKs.


## Conclusion

Adopting Liquid Glass well is mostly about letting the system work for you, then being disciplined and sparse with custom effects. Our tokenized approach complements Apple’s defaults by providing consistency, accessibility guardrails, and a single place to tune behavior across platforms and future variants. With the concrete plan above, we align closely with Apple’s guidance while preserving our visual identity, legibility, performance, and accessibility.
