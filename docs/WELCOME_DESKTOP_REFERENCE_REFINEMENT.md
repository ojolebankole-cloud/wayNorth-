# WAY/NORTH — Desktop Welcome Screen Reference Refinement

## Scope

This refinement targets the desktop welcome-screen composition shown in the supplied reference. It keeps WAY/NORTH's own brand, Christian welcome copy, existing welcome video, and current Skip/Continue navigation behaviour.

The implementation changes `lib/welcome/waynorth_welcome_screen.dart`, this document, and the matching entry in `docs/SHA256SUMS.txt`. No dashboard, Scripture feature, route destination, app identifier, platform icon, dependency, or video asset was changed.

## Desktop composition

- The desktop page is presented as a centred landscape canvas, capped at 1230 × 720 with the same approximately 1.708:1 proportion as the reference.
- A warm taupe surround and restrained cast shadow distinguish the application canvas from the desktop viewport.
- The existing `welcome_cross_hill.mp4` remains the full-bleed, looping, muted background video. The bundled poster remains the first-frame and playback-failure fallback.
- The left glass rail occupies 21% of the canvas width and spans the full canvas height. Its backdrop blur is applied to the video layer, with a fine vertical divider.
- The header spans the full canvas, uses a warm translucent blurred surface, and has a fine lower divider. The new Milestone 31 wayNorth logo and existing wordmark are retained; the desktop navigation and Skip action have improved contrast, spacing, and active-state definition.
- The progress dashes and two-line welcome heading are centred on the full canvas, not shifted into the area to the right of the rail.
- A broad lower curved glass veil uses `BackdropFilter` over the moving video and a warm gradient tint. It is intentionally not a flat opaque panel, so the footage remains visible through it.
- The lower journey indicator is a wide, shallow semicircle with a double arc, evenly spaced radial ticks, a centre marker, small step-range labels, a prominent `01` value, and the existing journey label.
- Back and Continue controls are positioned symmetrically using the local canvas width, rather than global screen dimensions. This keeps their placement stable at different desktop viewport sizes.

## Reference fidelity and content decisions

The reference's visual structure is followed: framed desktop canvas, left translucent rail, top navigation, centred hero copy, curved bottom blur, and a detailed lower semicircular instrument.

The reference's smart ring and product-specific `Ring DKEY` label are not copied. WAY/NORTH keeps its Christian landscape video as the hero visual; no unrelated product imagery or artificial product label is introduced.

The existing two-line WAY/NORTH welcome copy and journey step (`01`) are retained rather than replacing them with the reference's unrelated question and mood score.

## Mobile preservation

The mobile presentation remains full-screen and retains its existing video, poster fallback, top treatment, welcome copy, gauge treatment, and navigation actions. The desktop-only framing, left rail, desktop header surface, lower curved veil, and desktop gauge are isolated behind the desktop layout branch.

## Video lifecycle and navigation

The existing controller lifecycle is preserved:

- Loads `assets/video/welcome_cross_hill.mp4`.
- Loops playback.
- Mutes playback.
- Starts playback after initialization.
- Leaves the poster visible if initialization or playback is unavailable.
- Disposes the controller when the welcome screen is removed.
- Uses the existing fade transition to the dashboard from Skip and Continue.

## Verification

Completed source-level checks:

- Confirmed the new logo asset path exists and is used by the welcome header.
- Confirmed the existing video asset and poster paths remain unchanged and present.
- Confirmed the desktop-only rail, header surface, curved blur, and gauge are implemented in the desktop branch.
- Confirmed the mobile branch retains the prior full-screen composition and controls.
- Confirmed the welcome screen remains the entry screen in `lib/main.dart`.
- Confirmed only the welcome screen, this documentation file, and the corresponding SHA-256 manifest entry changed; the checksum for the updated Dart file was refreshed.

Flutter/Dart SDKs are not installed in the execution environment. Consequently `dart format`, `flutter analyze`, widget tests, and an actual Flutter desktop/web screenshot render could not be run here. The source is not being represented as runtime- or pixel-verified. Run the normal Flutter CI and compare desktop screenshots at 1280 × 720, 1440 × 900, and 1920 × 1080 before final visual sign-off.

**Status:** Desktop welcome-screen reference refinement implemented; Flutter runtime and screenshot verification pending.
