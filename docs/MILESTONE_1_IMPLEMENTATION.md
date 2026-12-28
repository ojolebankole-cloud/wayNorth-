# WAY/NORTH — Milestone 1 implementation report

## Delivered

The desktop home composition has been reorganized around the reference's two main territories:

- **Left / journey workspace:** editorial journey heading, primary Scripture-study surface, then the three existing supporting surfaces.
- **Right / companion workspace:** the existing independent transparent portrait composition and its profile, story, and metric surfaces.

The wide desktop layout uses a 56:44 split with a consistent 18 px inter-column gap. The split is deliberately retained because it matches the visible balance of the supplied tablet reference while giving the portrait column enough width for its independent composition.

## Responsive composition

- At widths of 1120 px and above, the two territories remain side by side.
- Below 1120 px, the territories stack in reading order rather than crushing the supporting cards or portrait into narrow columns.
- On wide layouts, the workspace height is derived from the actual content viewport, with a 470 px lower bound and 610 px upper bound. A small bottom allowance keeps the floating dock from covering as much of the composition on shorter Windows windows.
- The dashboard remains vertically scrollable for the existing Living Insights surfaces and narrower windows. The scroll area includes a bottom reserve for the floating navigation deck.

## Preserved

No Scripture, weather, location, portrait-catalogue, navigation, card content, or mobile-dashboard feature was intentionally removed or redesigned in this milestone. The welcome/weather strip remains a card until Milestone 2. Individual card styling, waveform geometry, globe treatment, glass styling, and navigation-dome styling are also intentionally deferred to their named milestones.

## Files changed

- `lib/main.dart` — responsive desktop composition, column split, vertical sizing, and dock-aware scroll reserve.
- `test/widget_test.dart` — desktop layout regression coverage at 1366×768 and 1024×768, alongside existing tests.
- `docs/WAYNORTH_WINDOWS_VISUAL_SPEC.md` — records the Milestone 1 composition decisions.
- `docs/reference/waynorth_dashboard_visual_reference.webp` — preserved copy of the supplied in-archive reference image for repeated comparison during later milestones.

## Verification status

The source and widget-test changes were inspected, and whitespace checks passed. Flutter/Dart SDK executables are not installed in this execution environment, so `dart format`, `flutter analyze`, widget tests, Windows build, and live screenshot comparison could not be run here. The new responsive widget test is included for the next GitHub Actions run. This milestone is implemented in source but is not yet runtime-verified or visually signed off on Windows.
