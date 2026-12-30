# WAY/NORTH — Milestones 34–36 Final Recheck & Packaging

## Launch entry and legacy welcome removal

- `WayNorthApp` now enters through `WayNorthLaunchExperience` as its single mobile app home route.
- The former church-on-the-hill video welcome screen is not present in the `lib/` source tree and has no route or widget references.
- The former `welcome_cross_hill.mp4` and four time-of-day launch videos are absent from the packaged project.
- Removed the orphaned `assets/images/welcome/cross_hill_poster.jpg` fallback and its now-unused asset-directory registration.
- No `video_player`, `video_player_win`, legacy welcome-screen, or old video-asset references remain in application source, tests, or dependency manifests.
- Removed the launch-card loading gauge. The welcome card remains visually hidden until local launch state is resolved, then enters with its coordinated fade/slide.

## Milestone 34 — Launch architecture

- One continuous launch composition; no separate splash-to-welcome route replacement.
- Launch is shown on every fresh app process launch. The saved completion flag selects first-time introduction versus Welcome Back copy only.
- Continue and Skip enter the dashboard; personalisation remains separate.
- Light/dark themes are present and the app currently follows the system theme (`ThemeMode.system`).
- Transparent edge-to-edge status bar is retained.

## Milestone 35 — SVG logo animation

- Uses `assets/brand/transparent_logo.svg` as the exact source artwork.
- Reveals the four agreed component regions in the agreed order, then performs simultaneous scale-down/upward pullback and a subtle vertical resting float.
- No light sweep, glow, bounce, rotation, or continuous scaling.
- Reduced-motion users receive the settled logo without entrance or float.
- Source limitation remains: the supplied SVG embeds a transparent PNG rather than separate vector paths; the original artwork is preserved and component regions are masked.

## Milestone 36 — Welcome card and integration

- Solid accent card, white logo/text, existing three messages, three indicators, Continue and Skip.
- Champagne/rose-gold bottom-to-middle background wash remains subtle.
- Card fade/slide overlaps the logo pullback. The main logo animation is not restarted when the card appears.
- First-time and returning-user experiences remain distinct without restarting personalisation.
- Added regression coverage asserting that the new welcome card has no legacy loading gauge.

## Recheck results

- Confirmed the only app home route is `WayNorthLaunchExperience`.
- Confirmed no video files remain in the packaged project.
- Confirmed no old video asset names, video-player APIs/dependencies, old mobile welcome widget names, or cross-hill poster references remain in source/tests/manifests.
- Confirmed the official SVG asset is present and the launch animation references it.
- Confirmed the status-bar overlay remains transparent and edge-to-edge is enabled in `main.dart`.
- ZIP integrity is checked after packaging.

## Verification limitation

Flutter and Dart SDKs are unavailable in this environment. The widget tests, analyzer, `flutter pub get`, and Android/iOS/web builds could not be executed here. This package has undergone source-level and archive-integrity checks, not runtime/device verification. Run the repository's GitHub Actions workflow before treating the result as fully build-verified.
