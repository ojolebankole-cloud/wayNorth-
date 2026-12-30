# WAY/NORTH — Milestone 34: Launch Architecture & Video Retirement

## Implemented

- Replaced the separate logo-splash → first-run video introduction → returning-user video welcome route chain with one `WayNorthLaunchExperience` entry surface.
- The unified launch surface is the app's home route and appears on every fresh process launch.
- The existing welcome-completion preference now selects launch copy only: first-time users receive the three introductory messages; returning users receive a Welcome Back message. It no longer selects a separate screen or bypasses launch.
- Continue advances the first-time messages; the final action and Skip enter the dashboard and persist completion.
- Added light and dark Material themes and set `ThemeMode.system`, so the launch background follows the active system-resolved theme.
- Removed the four time-of-day welcome videos, the `welcome_cross_hill.mp4` background, their obsolete screen/controller code, and the `video_player` / `video_player_win` dependencies.
- Confirmed there were no remaining application-code references to the video-player APIs after retiring the two launch surfaces.
- Added focused tests for first launch, returning launch, and Skip navigation.

## Source-level limitations / next milestone

- This source did not contain an application appearance preference or a Follow Device selector. Milestone 34 therefore uses the system appearance (`ThemeMode.system`) and provides both themes; connecting a user-selected Light / Dark / Follow Device preference requires the app appearance settings/state to be implemented or identified in a later integration pass.
- The launch screen currently uses the existing raster logo asset. The supplied `transparent_logo.svg` is reserved for the SVG/logo-animation milestone; this milestone is limited to launch architecture and video retirement.
- Flutter and Dart SDKs are not installed in this execution environment. `flutter pub get`, analyzer, tests, platform builds, and device rendering could not be run. The tests are added but not claimed as executed.
