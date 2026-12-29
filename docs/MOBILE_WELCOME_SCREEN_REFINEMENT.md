# WAY/NORTH Mobile Welcome Screen Refinement

## Scope

This change refines the existing mobile welcome-screen composition in
`lib/welcome/waynorth_welcome_screen.dart`. It does not replace the welcome
video, change the welcome copy, alter navigation destinations, or redesign the
desktop canvas.

## Implemented changes

- Removed the 10 px mobile canvas inset so the mobile experience no longer
  shows the unintended narrow edge strips.
- Enabled immersive system UI on Android and hid iOS status/navigation overlays
  while the welcome route is active. Normal edge-to-edge system UI is restored
  when the route is disposed.
- Replaced the oversized `ClipOval` lower overlay with a full-width,
  rectangular backdrop-blur treatment. A vertical shader fade softens the
  upper transition; a warm champagne/taupe gradient gives the lower area the
  photographic glass finish from the supplied reference.
- Preserved the looping, muted `assets/video/welcome_cross_hill.mp4` background
  and its poster fallback. The lower blur is applied over the moving video.
- Increased mobile brand-mark presence and refined the Skip pill sizing.
  The header continues to reference the approved
  `assets/brand/waynorth_logo.png` master logo.
- Repositioned the mobile journey gauge and controls to balance the lower
  composition, improved the central step contrast, made its value responsive
  to device width, and added the two small scale labels.
- Increased mobile gauge tick density to match the finer reference treatment.

## Preservation

- Welcome wording remains `Draw Near. Walk in His Light.`
- Journey step remains `01` / `BEGIN YOUR JOURNEY`.
- Skip and Continue retain their existing navigation callback.
- Video playback remains looping and muted.
- Desktop-specific layout and desktop gauge are unchanged.
- No dependencies or unrelated application features were changed.

## Verification

Source-level checks confirm the old mobile oval veil and 10 px inset are gone,
the video asset and poster fallback remain referenced, the approved logo is
still the header asset, and the mobile system-UI handling and gauge refinements
are present.

Flutter SDK was not available in the editing environment. Therefore
`flutter analyze`, automated tests, and actual Android/iOS device rendering
could not be executed here. These should be run in the project's GitHub Actions
workflow before release.
