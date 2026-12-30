# WAY/NORTH — Milestone 33
## First-run cinematic welcome, live video blur and liquid-glass surface

### Scope
- Added a separate first-run onboarding welcome screen.
- Kept `lib/welcome/waynorth_welcome_screen.dart` unchanged.
- Kept the existing dashboard implementation and layout unchanged.
- Preserved the existing white logo-animation screen and its component order.
- The new introduction appears once, immediately after the logo animation. Completion is persisted with SharedPreferences; later launches proceed to the existing welcome screen.

### Four time-of-day backgrounds
Bundled four optimised H.264 MP4 assets under `assets/video/onboarding_welcome/`:
- Sunrise: 05:00–06:59
- Sunny: 07:00–15:59
- Evening: 16:00–18:59
- Night: 19:00–04:59

Selection uses the device's local clock only. No location permission, GPS or network request is used. The screen checks the local clock once per minute and prepares a second video controller only when a scene change is required.

### Rendering
- Full-screen video uses the existing `video_player` dependency.
- The moving video is rendered through a second `ImageFiltered` video layer, so the blur is applied to the video image itself rather than to a static screenshot.
- A vertical `ShaderMask` feathers the blurred video from the lower screen towards the middle, avoiding a hard horizontal boundary.
- The card adds a live `BackdropFilter`, translucent champagne/rose-gold layers, rounded optical rim, restrained specular highlight and layered shadow. On native video-texture renderers, the lower video area is already blurred beneath the card. On Flutter web, `video_player` uses an HTML platform view; the extra blur layer is deliberately disabled there to avoid mounting the same DOM video twice. A CSS-filtered web video stage remains required.
- Scene changes use a cross-fade and a phase-specific colour/light treatment: dawn bloom, warm sunset dissolve, blue-hour veil and horizon glow.
- Reduced-motion preferences shorten/disable transition movement.
- The current card is a true frosted/translucent surface with live blur and optical edge treatment; physical lens refraction/chromatic dispersion is not claimed in this milestone. Shader-based liquid refraction was not added because current Flutter glass packages have renderer/platform constraints, including video-texture capture limitations.

### Welcome content and controls
- Three original welcome messages, each shown for six seconds.
- Three-position progress indicator.
- Skip and Next/Continue controls.
- The third message completes the introduction automatically after its six-second interval.
- Completion is saved before navigating to the pre-existing welcome screen.

### Asset weight
The four source GIFs totalled approximately 9.96 MiB. The bundled H.264 MP4s total approximately 1.30 MiB, about 87% smaller.

### Verification status
- ZIP integrity checked before extraction.
- Source files and required assets are present.
- Local-time phase unit tests added.
- Existing welcome screen source was not edited.
- Flutter and Dart SDKs were not available in this environment, so `flutter pub get`, analyzer, tests, platform builds and physical-device rendering have not been run. Native video texture filtering must be profiled on Android and iOS. Flutter's web `video_player` implementation uses an HTML platform view, so the video-filter layer needs a browser-specific CSS implementation and must not be treated as verified on mobile web yet.
