# Milestone 4 — Dot-matrix waveform implementation

## Reference inspection

The bundled `docs/reference/waynorth_dashboard_visual_reference.webp` was
re-inspected before implementation. It contains three relevant coral dot-matrix
visualizations: one broad waveform in the primary left information surface and
two smaller stacked waveforms in the right profile/metrics area. These are not
conventional line charts or equalizer bars.

## Changes

- Reworked the existing `NorthDotWavePainter` instead of replacing it.
- Replaced the eight-row, 104-column simplified pattern with a responsive
  fine-dot grid, dense continuous lower rows, multiple irregular Gaussian
  peaks of different heights, a subtle baseline and deterministic texture.
- Added very low-amplitude motion using the existing ambient animation; the
  overall reference silhouette remains stable while the dot envelope gently
  breathes.
- Preserved the coral palette and dark-mode colour variant.
- Reused the painter for two distinct stacked Life & Legacy companion strips,
  matching the reference's second waveform area without inventing new
  biblical metrics. The strips use separate phase/profile variants.
- Kept the separate Recent Discovery Lottie accent unchanged; it is not one of
  the reference dot-matrix waveforms.
- Added a widget regression test for all three waveform surfaces.

## Files changed

- `lib/main.dart`
- `test/widget_test.dart`
- `docs/WAYNORTH_WINDOWS_VISUAL_SPEC.md`
- `docs/MILESTONE_4_IMPLEMENTATION.md`

## Verification

Source-level review and ZIP integrity checks are available. Flutter/Dart SDKs
are not installed in this environment, so `dart format`, `flutter analyze`,
widget tests, Windows build and live screenshot comparison could not be run.
No runtime or visual pass is claimed.
