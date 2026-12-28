# Milestone 18 — Desktop Navigation, Transitions & Workspace Experience

## Scope and platform boundary

Milestone 18 upgrades navigation, overlays, and workspace presentation for the WAY/NORTH desktop family only: Windows and desktop-width Flutter Web. Android, iPhone/iOS, and mobile-web behaviour remains outside this milestone. The existing dashboard composition, navigation destinations, Scripture flows, character catalogue, workspace content, and visual identity are preserved.

## What changed

### 1. Shared desktop transition architecture

Added `lib/core/motion/waynorth_desktop_transitions.dart` as the shared transition layer for desktop overlays and routes.

- Desktop dialogs use a restrained fade, short vertical settle, and subtle scale reveal.
- Desktop page routes use a coordinated fade, directional slide, and small scale settle.
- Reverse transitions use a slightly shorter duration to make closing feel responsive.
- System reduced-motion preference removes spatial movement and reduces route timing.
- The helper explicitly falls back to the existing Material dialog/page behaviour below the 850 px desktop breakpoint.

### 2. Workspace entrance and internal destination changes

- The primary WAY/NORTH workspace now opens through the shared desktop overlay transition rather than the default abrupt dialog presentation.
- Workspace close remains barrier-dismissible and retains the existing close control.
- The command menu, companion picker, and home notices use the same desktop overlay language.
- Switching the workspace destination uses a keyed, short fade-and-directional reveal so the workspace frame remains stable while its content changes.
- Workspace content switching is gated to desktop widths; mobile workspace content keeps its previous rendering path.

### 3. Navigation dome refinement

- Preserved the five-position curved desktop dock and its circular icon composition.
- Retained the existing animated positional interpolation and selection label.
- Made dock position/label movement respect reduced-motion settings.
- Added visible keyboard focus feedback to desktop dock controls.
- Replaced the dock button's raw gesture-only activation with an `InkWell` interaction so mouse, touch, focus, and keyboard activation remain supported while retaining custom visual feedback.
- Existing swipe-to-change navigation remains intact.

### 4. Command menu and search

- Command menu entries now reveal in a restrained stagger after the desktop menu opens.
- Existing menu labels, destinations, hover states, and actions remain unchanged.
- Desktop Scripture search receives a refined fade/blur/slide/scale entrance and reduced-motion handling.
- The original mobile Scripture-search transition timing and visual behaviour are retained.

### 5. Daily Scripture route

- Opening the Daily Scripture status experience from desktop uses the shared desktop page transition.
- The route has a stable name (`/daily-scripture`) for future navigation diagnostics.
- The mobile route continues to use its previous `MaterialPageRoute` behaviour.

## Preservation checks

- No new package dependencies or remote assets were added.
- The Milestone 16 motion foundation is reused.
- The desktop dashboard layout and card composition are unchanged.
- Existing navigation destinations and callbacks are retained.
- Existing Bible book/chapter selection, search results, bookmarks, character selection, and Scripture status logic are not intentionally changed.
- The `_mobileDashboard()` implementation block is unchanged from the approved Milestone 17 source.
- Shared overlay helpers branch at the existing 850 px breakpoint so mobile dialogs keep their standard Material presentation.

## Files changed

- `lib/core/motion/waynorth_desktop_transitions.dart` — new shared desktop dialog, route, and workspace-content transition primitives.
- `lib/main.dart` — desktop route/overlay adoption, command-menu reveal, workspace content transition, reduced-motion dock behaviour, keyboard focus feedback, and desktop search refinement.
- `test/waynorth_milestone_18_navigation_transition_test.dart` — tests for desktop dialog presentation, mobile fallback, and keyed workspace content changes.
- `docs/MILESTONE_18_IMPLEMENTATION.md` — this implementation record.
- `docs/SHA256SUMS.txt` — regenerated project file manifest.

## Verification status

Performed in this environment:

- Source review against the approved Milestone 17 archive.
- Confirmed `_mobileDashboard()` is byte-for-byte unchanged from Milestone 17.
- Confirmed no package dependency or asset-manifest changes were introduced.
- ZIP integrity validation after packaging.
- YAML and JSON validation.
- Declared asset-path existence checks.
- Dart delimiter/string lexical sanity checks.
- Added widget tests for desktop overlay presentation, mobile fallback routing, and workspace content transitions.

Not performed in this environment:

- `flutter analyze`
- `flutter test`
- Windows build
- Flutter Web build
- Live keyboard and pointer testing on Windows
- Runtime screenshots or frame-time profiling

The Flutter and Dart SDKs are not available in this execution environment. The added tests are included but have not been executed here; no runtime pass is claimed.

## Acceptance checklist

From the project root, run:

```bash
flutter pub get
flutter analyze
flutter test
flutter build windows
flutter build web
```

Then inspect the desktop experience at 1024×768, 1280×720, 1366×768, 1600×900, and 1920×1080. Verify the dock with mouse and keyboard, swipe navigation, menu reveal, workspace open/close, destination changes, Bible book/chapter selection, search open/close and result selection, companion picker, Daily Scripture route, reduced-motion behaviour, and the mobile fallback at widths below 850 px.
