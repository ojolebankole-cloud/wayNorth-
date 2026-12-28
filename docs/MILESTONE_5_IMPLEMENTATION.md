# Milestone 5 — Recent Discovery light-card redesign

## Reference review

Re-opened `docs/reference/waynorth_dashboard_visual_reference.webp` before
implementation. The reference has differentiated supporting surfaces and a
large expressive waveform graphic in its secondary discovery/record area. For
WAY/NORTH, the approved direction is a light Recent Discovery card, while
retaining the existing coral `wave_accent.json` animation.

## Implementation

- Replaced the charcoal/black gradient with a warm-white gradient surface.
- Added a fine warm-grey border and restrained low-elevation shadow.
- Reworked the content hierarchy: coral identity mark and compact label,
  current passage, short supporting line, and daily-rhythm percentage.
- Enlarged the existing Lottie from a 42px-high inline element to a 118×90px
  visual anchored at the lower-right of the card.
- Kept the Lottie behind the content region, clipped to the card, excluded from
  semantics, and non-interactive so it cannot interfere with the card tap target.
- Preserved passage display, progress display, and tap-to-open reading action.
- Added a widget regression test for the light surface, content and Lottie size.

## Files changed

- `lib/main.dart`
- `test/widget_test.dart`
- `docs/WAYNORTH_WINDOWS_VISUAL_SPEC.md`
- `docs/MILESTONE_5_IMPLEMENTATION.md`

## Verification

The source was inspected and the project archive was checked for integrity.
Flutter/Dart are not installed in this environment, so formatting, analysis,
widget tests, Windows build and live screenshot comparison remain unverified.
No runtime/visual pass or GitHub push is claimed.
