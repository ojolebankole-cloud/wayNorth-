# WAY/NORTH — Milestone 24 Implementation Notes

## Scope

Milestone 24 refines the desktop dashboard composition only. The native mobile dashboard remains on its existing `_mobileDashboard` path. No web zoom behaviour is changed in this milestone; cross-device web zoom remains part of Milestone 25.

## 24.1 — Header and greeting behaviour

- The branded WAY/NORTH application toolbar is now explicitly keyed and remains outside the dashboard scroll viewport.
- The greeting, date, location, weather, humidity, refresh control, clock and attribution are now the first section inside the desktop dashboard's `SingleChildScrollView`.
- The dashboard cards and lower content share that same scroll view, so the greeting no longer behaves as a second fixed header.
- Added widget coverage for the widget-tree relationship and a real drag gesture: the app header remains stationary while the greeting moves with the dashboard.

## 24.2 — Biblical Companion composition

- Reserved a dedicated upper visual zone for the companion portrait.
- Moved the paired Life & Legacy and Scripture Thread waveform cards below the portrait zone.
- Reduced the portrait's occupied height and adjusted the waveform/story/metric proportions to preserve a clear vertical reading order.
- Kept the existing character identity, metadata, actions, glass surfaces, waveform painters and metric content.
- Added a geometry regression assertion that the portrait's layout bounds end before the waveform-card row begins.

## 24.3 — Responsive desktop dashboard

- Retained the existing desktop breakpoint strategy: narrow desktop windows use a vertically stacked workspace; wider desktop windows retain the two-column workspace.
- Kept the existing responsive content viewport sizing and scroll behaviour rather than shrinking the dashboard to force all content into a short viewport.
- Expanded the desktop overflow regression matrix to cover 1024×768, 1280×720, 1366×768, 1440×900, 1600×900 and 1920×1080.
- Existing lower dashboard sections remain in the same order and remain reachable through the dashboard scroll view.

## 24.4 — Existing identity preserved

- No brand palette, typography, card copy, navigation destinations or interaction callbacks were intentionally redesigned.
- The native mobile dashboard implementation was not edited.
- Milestone 23's shared glass architecture was retained.

## Verification status

- Static delimiter scan: passed for `lib/main.dart` and `test/widget_test.dart`.
- Patch whitespace/conflict scan: pending toolchain-independent check during packaging.
- Flutter formatter, analyzer and widget tests: not run in this environment because the Flutter/Dart SDK is unavailable.
- Git push and GitHub Actions build: not performed, in accordance with the project's no-push-until-Milestones-23–25-are-complete rule.

Runtime and widget-test verification is still required before Milestone 24 can be called fully verified.
