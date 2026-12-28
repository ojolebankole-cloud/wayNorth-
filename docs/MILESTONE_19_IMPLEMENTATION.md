# Milestone 19 — Immersive Scripture Experience (Desktop)

## Scope

Milestone 19 upgrades the desktop Daily Scripture experience for Windows and desktop-width Flutter Web. The existing mobile dashboard and mobile archive presentation are intentionally preserved. The established warm/coral WAY/NORTH identity, existing Scripture data, weekly availability rules, photography assignments, editorial composition assignments, and 16 composition families remain the source of truth.

## Experience changes

### 1. Coordinated immersive-screen entrance

- Added a desktop-only staged entrance for the header, weekly progress, artwork stage, and footer.
- The entrance begins after the Scripture data and first artwork are ready, avoiding an animation that completes behind the loading state.
- The entrance uses restrained fade and directional movement, with no layout rearrangement.
- Reduced-motion settings bypass the spatial reveal.

### 2. Editorial Scripture reveals

- Added `DesktopScriptureReveal` and `DesktopScriptureMotion` as reusable desktop-only presentation primitives.
- Scripture content now receives a motion treatment derived from the existing composition plan's motion instruction.
- Motion families receive different directional offsets and timings: line/word rises, vertical reveals, cover slides, split reveals, drop-cap/letterform expansion, depth-inspired reveals, and quiet default fades.
- The reference and WAY/NORTH edition mark receive a restrained secondary reveal.
- The existing composition family, typography, photo choice, focal point, line-break plan, and Scripture wording are unchanged.
- The reveal automatically becomes static below the 850 px desktop breakpoint and when reduced motion is enabled.

### 3. More intentional weekly navigation

- Desktop day labels now have clearer hover/focus affordances, tooltips, and semantic button/selected/availability information.
- The active desktop day segment receives a slightly stronger animated height and typography emphasis.
- Existing availability rules remain authoritative: future days cannot be opened, and locked-day feedback is retained.
- Desktop users can move between available days using the left/right arrow keys while the artwork stage is focused.
- Added restrained previous/next controls over the artwork, with tooltips and the existing day-selection logic.
- Existing tap zones and horizontal swipe behaviour remain available.

### 4. Desktop archive presentation

- Previous weeks now open in a centered, dark editorial dialog on desktop, using the shared `WayNorthDesktopTransitions` overlay transition.
- The desktop archive panel has clearer hierarchy, a short explanatory line, and a dedicated close control.
- The mobile bottom-sheet archive retains its previous structure and presentation.
- Selecting an archive still uses the existing weekly collection and artwork preparation flow.

### 5. Shared route consistency

- The desktop Daily Scripture hero now opens the immersive screen through `WayNorthDesktopTransitions.page`.
- The route is named `/daily-scripture` and respects reduced-motion preferences.
- The existing daily Scripture hero, verse selection, and destination remain unchanged.

### 6. Ambient lifecycle and reduced motion

- The existing low-amplitude ambient artwork scale remains in place.
- Its cycle remains 26 seconds; the controller stops when system reduced motion is requested and resumes when that preference is removed.
- The editorial transition and screen entrance also respect reduced motion.

## Architecture added

- `lib/daily_scripture/desktop_scripture_motion.dart` — desktop-only reusable editorial reveal primitives and motion mapping.

## Files changed

- `lib/daily_scripture/desktop_scripture_motion.dart` — new desktop Scripture motion primitives.
- `lib/daily_scripture/scripture_editorial_artwork.dart` — applies composition-aware reveals to Scripture content and reference.
- `lib/daily_scripture/daily_scripture_status_screen.dart` — staged desktop entrance, accessible day selection, keyboard navigation, artwork controls, desktop archive dialog, and reduced-motion-aware ambient lifecycle.
- `lib/daily_scripture/daily_scripture_hero.dart` — uses the shared desktop page transition for the immersive Scripture route.
- `test/waynorth_milestone_19_scripture_motion_test.dart` — motion mapping, desktop reveal, and mobile static-fallback widget tests.
- `docs/MILESTONE_19_IMPLEMENTATION.md` — this implementation record.
- `docs/SHA256SUMS.txt` — regenerated project file manifest.

## Preservation checks

- No Scripture verse data or weekly assignment logic was changed.
- No photography catalogue, asset, or composition-family definitions were changed.
- The 16 editorial composition families and persisted composition assignments remain intact.
- Future-day locking and archive selection continue to use the existing Scripture engine.
- `lib/main.dart` is unchanged from Milestone 18, including `_mobileDashboard()`.
- No new package dependencies or remote assets were added.
- Mobile-specific reveal branches return the original static content; the mobile archive continues using its prior bottom-sheet layout.

## Verification status

Performed in this environment:

- Inspected the Milestone 18 source and existing Scripture engines, composition planner, photography engine, hero, and status screen before editing.
- Confirmed the desktop-only reveal is gated at the existing 850 px breakpoint and reduced-motion preference.
- Confirmed `lib/main.dart`, including the mobile dashboard, is unchanged from Milestone 18.
- Ran Dart source delimiter/string structural sanity checks on changed Dart files.
- Validated project YAML and JSON assets.
- Checked declared asset paths.
- Regenerated the SHA-256 manifest.
- Verified the final ZIP archive integrity.

Not performed in this environment:

- `flutter analyze`
- `flutter test`
- Windows build
- Flutter Web build
- Runtime screenshot inspection or frame-time profiling
- Live mouse/keyboard testing on Windows

The Flutter and Dart SDKs are not installed in this execution environment. The new and existing tests are included but have not been executed here; no runtime pass is claimed.

## Acceptance checklist

From the project root, run:

```bash
flutter pub get
flutter analyze
flutter test
flutter build windows
flutter build web
```

Then inspect the desktop experience at 1024×768, 1280×720, 1366×768, 1600×900, and 1920×1080. Verify initial reveal timing, all 16 composition motion families, day selection, future-day locking, arrow-key navigation, previous/next controls, archive dialog selection and dismissal, return-to-current-week, reduced-motion behaviour, Scripture readability, and the mobile fallback below 850 px.
