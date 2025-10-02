# Liquid Glass Adoption Plan  
Version: 1.0  
Owner: UI/Platform  
Created: 2025-10-01  
Status: Deprecated (Merged into AGENTS.md Backlog)

---

## 1. Purpose

Transition the KnowYour UI from manually assembled “glass-like” visuals to Apple‑recommended Liquid Glass usage (macOS 26 / iOS 26). Goals:

- Leverage system-provided dynamic materials (navigation/toolbar/sheets)  
- Use `glassEffect(_:in:)` selectively for high-value custom surfaces  
- Reduce visual noise and overdraw  
- Improve accessibility & adaptation under Reduced Motion / Reduced Transparency  
- Create a resilient, token-based design layer for future evolution

---

## 2. Guiding Principles

- System First: Prefer default NavigationStack / toolbars / sheets appearance  
- Minimalism: Limit custom Liquid Glass to ≤ 4 surfaces per major screen  
- Tokenization: Centralize material, stroke, highlight, shadow semantics  
- Accessibility: Every visual enhancement must degrade gracefully  
- Performance: Avoid stacked materials and redundant gradients  
- Consistency: Only one emphasis-level glass surface per functional cluster

---

## 3. Scope (In-Scope / Out-of-Scope)

- In: Toolbar/selection clusters, floating add button, person cards overlay simplification, pills styling refinement, share sheet actions, animation adaptation, accessibility variants, performance profiling  
- Out (Phase 1–2): Theming engine, full parallax / physics effects, runtime material customization UI

---

## 4. Execution Phases (High-Level Timeline)

| Phase | Name | Goal | Est. Duration |
|-------|------|------|---------------|
| 0 | Audit & Baseline | Inventory + metrics | 0.5d |
| 1 | Structural Simplification | Remove conflicting backgrounds | 0.5–1d |
| 2 | Token System | Centralize glass semantics | 0.5d |
| 3 | Controlled Adoption | Apply `glassEffect` selectively | 1d |
| 4 | Accessibility Fallbacks | Graceful degradation | 0.5d |
| 5 | Animation Refactor | Consistent & adaptive motion | 0.5d |
| 6 | Performance Optimization | Reduce layers/overdraw | 0.5d |
| 7 | Component Alignment | Pills, share sheet, cards | 1d |
| 8 | Documentation & Tests | Codify + snapshot matrix | 0.5–1d |
| 9 | Validation & Sign-off | Metrics & acceptance | 0.5d |

---

## 5. Detailed Phase Breakdown

### Phase 0 – Audit & Baseline (Checkpoint: CP-0)
- grep all occurrences of `.background(` and `Material` / `glassEffect`
- Screenshot matrix: (Light/Dark) × (Reduce Transparency ON/OFF)
- Record CALayer count & overdraw using Xcode’s Debug View Hierarchy & Core Animation
- Create `AUDIT.md` with:
  - Table: Component | Current Layers | Uses Material? | Overdraw Risk
  - Candidate removals (priority: High/Medium/Low)
- Deliverable: CP-0 tagged summary

### Phase 1 – Structural Simplification (CP-1)
- Remove (or flag for removal) non-essential root multi-layer gradient stacks in `TeamGridView`
- Allow native toolbar background (no enclosing custom capsule unless justified)
- Strip nested materials on selection cluster (keep simplest interim styling)
- Deliverable: Build with no visual regressions + updated audit delta

### Phase 2 – Token System (CP-2)
Create `Design/GlassTokens.swift`:
```swift
enum GlassSurface { case base, elevated, emphasis }

struct GlassSpec {
    let effect: GlassEffectKind   // wrapper over material or glassEffect variant
    let highlight: GlassHighlight // gradient / none
    let stroke: StrokeStyleSpec?
    let shadow: ShadowSpec?
    let fallbackColor: Color
}
```
Mapping table (documented in code comments):
- base → subtle / system fill fallback
- elevated → thin + highlight
- emphasis → thin + additional subtle radial + stronger stroke

Deliverable: Tokens integrated but not yet widely applied.

### Phase 3 – Controlled glassEffect Adoption (CP-3)
Apply `glassEffect` only to:
- Add (floating) button container
- Active selection action capsule
- Optional: Share summary header (if present)
All other previous “glass” styled controls revert to simpler styling or plain system buttons.

### Phase 4 – Accessibility Fallbacks (CP-4)
Add environment checks:
- `@Environment(\.accessibilityReduceTransparency)` → replace material with `fallbackColor`, remove highlight, reduce stroke
- `@Environment(\.accessibilityReduceMotion)` → disable scale springs; use opacity fade only
- `@Environment(\.differentiateWithoutColor)` → add supplemental icon/state badge where color indicated selection

Deliverable: Snapshot diff set under each accessibility condition.

### Phase 5 – Animation Refactor (CP-5)
Create `AnimationPalette.swift`:
- `tapMicro`: `.easeOut(duration: 0.12)` (if motion allowed)
- `clusterAppear`: spring (response: 0.35, damping: 0.85) else linear fade 0.18
- `selectionTransition`: asymmetric (insert scale+fade, remove fade) w/ motion gating

Remove inline `.animation` on views; replace with explicit `withAnimation` blocks or state-driven transitions referencing palette.

### Phase 6 – Performance Optimization (CP-6)
- Remove stacked radial gradients from non-emphasis surfaces
- Confirm ≤ 1 blur-producing layer per custom glass surface
- Re-profile overdraw; target ≥ 15% reduction from baseline
- Document results in `PERFORMANCE.md`

### Phase 7 – Component Alignment (CP-7)
Adjust components:

| Component | Change | Token |
|-----------|--------|-------|
| Toolbar group | Native toolbar items; optional emphasis if group retained | elevated |
| Selection actions | Only when active, emphasis token | emphasis |
| Add button | Floating glass with subtle halo | elevated |
| Team pills | Remove glass for unselected; selected uses base or accent fill | base |
| PersonCard | Reduce text overlay opacity; optional small local background blur under text if readability suffers | base |
| Share sheet buttons | Switch to system list style; limit to one (optional) glass emphasis area | base / elevated |

### Phase 8 – Documentation & Tests (CP-8)
- Update `UI-DESIGN-GUIDE.md`: token reference, DO/DON’T gallery
- Add `LIQUID_GLASS_USAGE_MATRIX.md` (Surface vs Context)
- UI Tests:
  - Launch args: `-UITestReduceMotion YES`, `-UITestReduceTransparency YES`
  - Snapshot harness (naming convention: `LG_<context>_<mode>_<access>.png`)
- Unit tests for token fallback logic

### Phase 9 – Validation & Sign-Off (CP-9)
Checklist:
- ≤ 4 glass surfaces (home/primary screen) PASS/FAIL
- All toolbar areas free of redundant custom backgrounds
- Accessibility snapshots legible & contrast-compliant
- Performance target met (document metrics)
- Design review sign-off logged in `FINAL-LIQUID-GLASS-ADOPTION.md`

---

## 6. Resilience & Restart Strategy

Each phase ends with:
- Commit including `CP-x` tag in commit message: `chore(ui): liquid glass phase X (CP-x)`
- Markdown artifact summarizing scope + decisions
- Screenshots stored under `Design/Reference/CP-x/`

If interrupted:
1. Open last CP file → read incomplete tasks.
2. Resume next unchecked task in that phase list.
3. Never jump phases without prior CP artifact.

---

## 7. Deliverables Checklist

| Artifact | Phase | Description |
|----------|-------|-------------|
| AUDIT.md | 0 | Baseline metrics |
| GlassTokens.swift | 2 | Token definitions |
| AnimationPalette.swift | 5 | Central animation semantics |
| PERFORMANCE.md | 6 | Before/after metrics |
| LIQUID_GLASS_USAGE_MATRIX.md | 8 | Approved usage grid |
| FINAL-LIQUID-GLASS-ADOPTION.md | 9 | Executive summary |
| Screenshot Matrix | 0–9 | Stored per checkpoint |

---

## 8. Acceptance Criteria

- System containers (Nav/Toolbar) free of forced custom backgrounds (unless justified & documented)
- Exactly defined token usage—no ad-hoc gradients outside tokenized surfaces
- All custom glass surfaces pass:
  - Reduce Transparency: fallback solid backgrounds
  - Reduce Motion: no scale animations
  - Contrast ratio ≥ 4.5:1 for text overlays
- Snapshot test pass across modes
- Overdraw reduction documented (≥ 15% improvement in hot zones)
- ≤ 1 emphasis glass surface per primary screen context

---

## 9. Risk Register

| Risk | Impact | Mitigation |
|------|--------|------------|
| Visual “flatness” perception | Medium | Provide before/after design rationale & gallery |
| Missed accessibility fallback | High | Automated UI test matrix |
| Token misuse proliferation | Medium | Add lint rule (future) + matrix doc |
| Performance gains negligible | Low | Adjust removal scope (phases 6–7) |

---

## 10. Glossary

- **Glass Token**: Structured definition bundling effect, stroke, highlight semantics.
- **Emphasis Surface**: Highest-priority functional layer (e.g., active selection cluster).
- **Overdraw**: Multiple pixel passes due to layered semi-transparent views.
- **Fallback Mode**: Visual state under reduced transparency or motion constraints.

---

## 11. Next Immediate Actions (To Start Phase 0)

1. Run pattern search for material usage  
2. Capture baseline screenshots  
3. Build AUDIT.md skeleton  
4. Log CP-0 after completion  

---

## 12. Open Questions (To Clarify Before Phase 2)

- Do we retain any brand gradient in root background? (Decision affects Phase 1 scope)
- Should PersonCard gain localized `glassEffect` behind text for dark images?
- Are pills intended to communicate hierarchy strongly enough to justify any glass usage?

---

## 13. Change Log

| Version | Date | Author | Notes |
|---------|------|--------|-------|
| 1.0 | 2025-10-01 | System Plan Draft | Initial execution plan |

---
