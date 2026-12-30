# WAY/NORTH — Milestone 36 Implementation Report

## Completed source changes

### Launch composition
- Kept one launch route for the logo and welcome card; no splash-to-welcome route replacement was introduced.
- Added a coordinated welcome-card entrance: delayed fade and small upward movement begin while the logo is in its pullback/reposition phase.
- The main logo remains mounted throughout the card entrance. The small white logo in the card uses the same supplied artwork in a static mode, so it does not restart the primary animation.
- Kept the existing three first-run messages, three progress indicators, Continue and Skip actions.
- Returning users see the Welcome Back copy and can enter the app directly.
- Launch completion remains a copy-selection preference; it does not gate the launch experience or restart profile personalisation.

### Background and card treatment
- Kept the clean appearance-aware white/dark base.
- Used a subtle bottom-to-middle champagne/rose-gold gradient with alpha 0x1F (about 12.2%).
- Kept the welcome card solid WAY/NORTH accent colour, with white text and white-tinted transparent logo artwork.
- Removed no additional visual assets or dependencies in this milestone; the Milestone 34 video retirement remains intact.
- Used the existing Manrope theme font.

### Device status bar and edge-to-edge layout
- Enabled edge-to-edge system UI mode at app startup.
- Added transparent status-bar and navigation-bar styling with icon brightness adapted to the active light/dark theme.
- Removed the launch screen's top SafeArea so its background and composition extend underneath the status bar.
- Changed the mobile dashboard to paint beneath the status bar while retaining the bottom safe inset for system navigation. Desktop keeps its normal safe bounds.

### Motion accessibility
- The card entrance becomes immediate when `MediaQuery.disableAnimations` is true.
- The main logo's reduced-motion behavior remains in place from Milestone 35.
- The card's small logo is static and does not create a second animation sequence.

## Tests added or adjusted
- Added `test/waynorth_milestone_36_launch_integration_test.dart` covering transparent status bar, light/dark status icon treatment, returning-user copy, first-run message progression, compact phone layouts, and static card logo behavior.
- Updated the dashboard widget-test helper to wait for the choreographed card entrance before tapping Skip.
- Existing Milestone 34/35 tests remain in the project.

## Verification limitations
- Source-level review and archive integrity checks were performed.
- Flutter/Dart executables are not installed in this environment. `flutter pub get`, `dart format`, `flutter analyze`, `flutter test`, Android/iOS builds, and physical-device checks could not be executed here.
- The project currently sets `ThemeMode.system` at the application root. This supports Follow Device behavior and the launch adapts to the resolved light/dark theme. A separately persisted user-selectable Light/Dark/Follow Device control was not found in the inspected source, so this milestone does not claim to have added or verified such a settings control.
