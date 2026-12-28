# WAY/NORTH Desktop Reference Rebuild — Implementation Report

## Source project
- Updated the supplied `wayNorth--main` Flutter project in place.
- Retained the existing project identity, asset library, mobile dashboard, workflows, and app structure.
- Did not use an external or outdated repository as a replacement source.

## Implemented
- Reworked the Windows/desktop dashboard into a landscape two-column composition.
- Added reusable blurred translucent glass surfaces with restrained borders and shadows.
- Added a primary reading/study surface with a dense coral dot-matrix waveform and baseline.
- Added separate light library and dark recent-discovery surfaces.
- Rebuilt the right-side companion area as a layered composition; the bundled transparent WebP portrait is positioned independently and is not placed in a white avatar card.
- Added overlapping profile metadata, glass information panel, compact metrics, and floating dark status chip.
- Replaced the desktop pill/row navigation with a raised curved dome, circular arc buttons, a dark centre selection, tap selection, horizontal swipe selection, and animated icon swapping.
- Kept the mobile dashboard path separate and retained the original mobile widget test.
- Added a desktop widget smoke test and a visual specification document.

## Asset verification
- Character catalogue: 55 entries.
- Catalogue image paths missing: 0.
- Transparent character assets are already included in the supplied project; no external portrait was substituted.

## Verification performed in this environment
- ZIP extraction completed successfully.
- Project structure and Flutter manifest inspected.
- Catalogue asset references checked: all 55 resolve.
- Dart source delimiter scan passed.
- Project archive integrity checked after packaging.
- File count and SHA-256 manifest included in this ZIP.

## Verification not performed
The environment did not have Flutter, Dart, or a Windows desktop compiler installed. Consequently, `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build windows --release`, and a live Windows screenshot comparison were not run. The included desktop test is ready to run on a Flutter-enabled machine. A Windows screenshot comparison is still necessary to tune the portrait scale, typography, and exact spacing against the perspective-distorted reference photograph.

## Important visual note
The reference photograph is low-resolution and perspective-distorted. Exact font files, pixel coordinates, and blur parameters are not recoverable from it. The implementation follows the visible proportions, layering, surface language, and interaction model rather than claiming pixel-identical measurements.


## Home screen interaction update (2026-12-28)
- Replaced the desktop Search Scripture placeholder with a blurred/dimmed modal search layer, live keyword filtering, suggested topics and passage results.
- Search currently indexes the bundled KJV sample verses from the home experience and verse carousel; a full 66-book Bible corpus or configured search API is not present and remains a separate integration requirement.
- Added a periodically animated and tap-animated notification bell with a notification information surface.
- Added a custom WAY/NORTH command menu with six destinations/actions and desktop hover feedback.
- Upgraded the profile control to a premium account-circle treatment while preserving the character picker.
- Changed the companion heart action from character selection to a toggleable, animated coral love state.
- Added widget tests for search overlay/filtering and the command menu.
- Environment limitation remains: Flutter/Dart SDK and Windows toolchain are unavailable here, so runtime tests/build and screenshot comparison were not executed.


## Earth Globe & Typography Update
See `EARTH_GLOBE_AND_TYPOGRAPHY_UPDATE.md` for the exact image provenance, typography assignments, and verification boundaries.

## Milestone 16 — Desktop Motion Foundation & Living Interface

Milestone 16 adds a shared, reduced-motion-aware motion system for the Windows and desktop-web experience. New central motion tokens and reusable reveal, hover, pointer-press, and ambient-atmosphere primitives are integrated into the desktop dashboard entrance sequence and key study/supporting surfaces. The desktop's existing visual composition and the mobile dashboard source branch are preserved. See `docs/MILESTONE_16_IMPLEMENTATION.md` for the detailed change inventory and verification boundary. Flutter/Dart runtime validation remains pending because the SDK is not available in the implementation environment.

## Cinematic welcome surface — 28 December 2026

- Added a dedicated first-run welcome surface before the existing `WayNorthHome` dashboard. Skip and the circular continue control transition into the existing dashboard; the existing dashboard implementation was not replaced.
- Added the supplied 7.625-second, 960×540 H.264 church-on-the-hill video as a muted, continuously looping background asset, with a poster frame used while the player initializes or when a platform video backend is unavailable.
- Recreated the supplied desktop composition with a centred 1230×720 maximum canvas, a full-width header, a 21% translucent blurred left rail, a cinematic main stage, and a curved lower glass/dome treatment with radial ticks and circular controls.
- Added a full-height mobile composition using the same video, warm colour treatment, header, centred progress/heading, and curved lower gauge; desktop navigation items are hidden on narrow screens.
- Added `video_player` and `video_player_win` dependencies for supported mobile/web playback and Windows desktop playback.
- Verification limitation: this environment does not contain the Flutter or Dart SDK, so `flutter pub get`, `dart format`, `flutter analyze`, widget tests, and native/web builds could not be executed here. The YAML was parsed successfully and the packaged assets were checked. A real-device and desktop visual pass is still required before release sign-off.


## Milestone 22 — Champagne Rose Gold colour-system completion (2026-12-28)

Applied the approved Champagne Rose Gold palette across shared app accents, theme seed colour, interactive states, charts, progress indicators, feature-card gradients, and welcome-screen typography. The primary ink token now uses Deep Taupe rather than near-black. See `docs/MILESTONE_22_CHAMPAGNE_ROSE_GOLD_UPDATE.md` for the palette and scope.
