# Milestone 17 — Desktop Dashboard Experience Upgrade

## Scope and platform boundary

Milestone 17 upgrades the existing WAY/NORTH desktop dashboard only: the Windows application and desktop-width Flutter Web experience. Android, iPhone/iOS, and mobile-web dashboard implementations are out of scope. The established desktop visual identity, 56:44 wide composition, narrow-desktop stacked composition, card order, colour palette, typography, portrait assets, Scripture content, and existing actions are preserved.

## Dashboard motion work

### Scripture study surface

- The daily-objective progress track now eases to its current value instead of appearing abruptly.
- The percentage readout uses a restrained fade/vertical transition when its value changes.
- The activity sparkline is revealed from left to right and interpolates its live-session progress value.
- The sparkline continues to represent the current session only; no historical or fabricated activity data has been introduced.
- Reduced-motion preference disables the progress and number transitions.

### Recent Discovery

- Passage changes use a short editorial fade and directional reveal.
- The daily-rhythm percentage changes with a compact fade/slide treatment.
- Existing artwork, card arrangement, content, and navigation action are retained.

### Creation at a Glance

- The existing Earth artwork, warm coral surface, composition, and Explore action are preserved.
- It continues to benefit from the Milestone 16 desktop hover/press motion foundation and its existing restrained ambient/interaction movement.
- No replacement globe asset or new rendering dependency was introduced.

### Biblical Companion

- Character identity (name and role) transitions as a single coordinated content group.
- Portrait artwork crossfades and shifts subtly when the selected character changes.
- Existing portrait positioning, transparent artwork, catalogue facts, waveforms, story panel, favourite interaction, and selection behaviour remain intact.
- Reduced-motion preference removes the new identity and portrait transitions.

### Living Insights

- Each insight panel now has an independent, restrained desktop hover response.
- Activity sparkline reveal and live progress changes are animated.
- The heartbeat illustration uses a slower ambient cycle and becomes static when reduced motion is requested.
- The heartbeat remains explicitly labelled as illustrative, not a health reading.
- The Today’s Verse content and attribution are unchanged.

### Daily Scripture hero

- The existing Daily Scripture hero receives the shared desktop hover treatment while retaining its existing internal artwork/composition engine and placement as the final desktop dashboard element.

## Preservation and architecture

- Milestone 16 motion primitives and tokens are reused; no competing animation framework was added.
- No new package dependencies, remote assets, or network requests were introduced.
- Existing Scripture engines, persistent assignments, daily photography/composition data, character catalogue, and navigation actions were not intentionally changed.
- Desktop-only wrappers remain in `_desktopDashboard`; the mobile dashboard branch was not modified by this milestone.

## Files changed

- `lib/main.dart` — desktop dashboard card motion, live progress transitions, companion identity/portrait transitions, insight hover and reduced-motion handling.
- `docs/MILESTONE_17_IMPLEMENTATION.md` — this implementation record.
- `docs/SHA256SUMS.txt` — regenerated project file manifest.

## Verification status

Performed in this environment:

- Source diff review against the approved Milestone 16 ZIP.
- Project archive extraction and structural checks.
- YAML and JSON validation.
- Asset-path existence checks for declared bundled assets.
- Dart delimiter/string lexical sanity check.
- Confirmation that the mobile dashboard implementation block is unchanged from Milestone 16.

Not performed here:

- `flutter analyze`
- `flutter test`
- Windows build
- Flutter Web build
- Live pointer/keyboard interaction testing
- Runtime screenshots or frame-time profiling

The Flutter and Dart SDKs are not available in this execution environment. These runtime checks must be completed in a Flutter-enabled environment; no runtime or frame-rate pass is claimed.

## Acceptance checklist

From the project root, run:

```bash
flutter pub get
flutter analyze
flutter test
flutter build windows
flutter build web
```

Then inspect the desktop dashboard at 1024×768, 1280×720, 1366×768, 1600×900, and 1920×1080. Confirm that the wide and narrow desktop compositions remain intact; verify hover enter/exit, press feedback, character switching, live progress changes, reduced-motion behaviour, Daily Scripture hero interaction, keyboard navigation, and the absence of layout overflow. Mobile layouts remain outside this milestone's implementation scope.
