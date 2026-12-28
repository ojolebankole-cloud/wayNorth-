# Milestone 7 — Biblical Companion composition

## Reference inspection
Reopened `docs/reference/waynorth_dashboard_visual_reference.webp` and inspected the active Abel portrait asset at `assets/images/WAYNORTH_Bible_Avatar_Library/old_testament/abel/abel.webp`. The reference places identity and compact metadata beside a large, independent portrait; information surfaces are layered around the lower body, not across the face.

## Implementation
- Rebuilt `_NorthCompanionComposition` as a deliberate profile composition with an upper-left identity block, upper-right actions, right-anchored transparent portrait, and a reserved left metadata lane.
- Increased the portrait's role as the visual anchor while preserving the existing source WebP, transparent cut-out, selection tap target, fade-in and restrained interaction motion.
- Moved the Scripture Profile chip to the lower garment area and balanced it against the Life & Legacy panel and its two distinct dot-matrix waveforms.
- Repositioned the Story Worth Knowing panel to overlap the lower portrait/body area while keeping the character's face clear.
- Aligned the Portraits and Scripture metrics into a consistent bottom row; moved the Growing in the Word chip above the story panel so it no longer competes with the story copy.
- Kept character name, role, age/lifespan context, testament, portrait count, Scripture count, love action, character picker and Explore interaction. No unrecorded biblical age or biographical detail was invented.
- Added a widget regression test for the profile identity, portrait anchor and supporting information surfaces.

## Files changed
- `lib/main.dart` — rebuilt `_NorthCompanionComposition`.
- `test/widget_test.dart` — added companion composition regression coverage.
- `docs/WAYNORTH_WINDOWS_VISUAL_SPEC.md` — documented the Milestone 7 composition rules.
- `docs/MILESTONE_7_IMPLEMENTATION.md` — this report.
- `docs/SHA256SUMS.txt` — refreshed checksums.

## Verification
The reference image and active Abel portrait asset were inspected directly. Flutter and Dart executables are not installed in this environment, so `flutter analyze`, widget tests, Windows build and live screenshot comparison could not be run. The implementation is source-complete but requires runtime visual verification on Windows before visual acceptance. No GitHub push was made.
