# Human-Action Items — KnowYour

Items that require human interaction, physical hardware, or external credentials outside unattended execution:

- **Physical iOS/iPadOS device install & notification permission verification:** Testing real push/local notification banners, camera capture (`UIImagePickerController`), and photo library permissions on physical iPhone/iPad hardware.
- **macOS Developer ID distribution / notarization & App Store Connect:** Uploading to TestFlight / App Store Connect or publishing notarized DMGs (not performed in this unattended run; local Release build + CodeSign seal verification performed).
- **Optional branch cleanup:** After reviewing `main`, delete the superseded local/remote branch `fix/navigation-stack-nesting` (and local `integrate/fix-navigation-stack`) if no longer needed (kept untouched in case any external reference exists). Wait: note `portfolio/PLAN.md` suggested deleting `fix/navigation-stack-nesting` once verified on `main` — we will evaluate cleanly at Phase 4.
- **Optional existing stash review:** `stash@{0}: WIP on main: 4600c88 fix(data): Enhance DTO decoding robustness` predates this session; left untouched so no prior work is lost.
- **Optional `KnowYourTeamTests/headshots/` review:** Existing stock portrait fixtures downloaded via `unsplash.py` remain in git for existing tests; portfolio screenshots generated in this run use programmatic synthetic avatars instead.
- **Optional Xcode GUI toggle for `Inject Git Version`:** The `xcodeproj` CLI does not expose `"run-on-every-build": true`, so clean builds always stamp the current git version (`YYYY.M.D`, `YYYYMMDDNN`, `GitCommit`), while incremental builds skip the script phase unless **"Based on dependency analysis"** is unchecked once in Xcode's Build Phases UI.
