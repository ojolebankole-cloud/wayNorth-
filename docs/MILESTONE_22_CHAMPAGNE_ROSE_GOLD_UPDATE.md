# Milestone 22 — Champagne Rose Gold Accent System

## Approved palette

- Primary accent — Champagne Rose Gold: `#C6A490`
- Highlights — Soft Metallic Gold: `#D8B394`
- Light accents — Light Champagne: `#E8C8B2`
- Depth and shadows — Warm Bronze: `#A9826E`
- Dark accents — Deep Taupe: `#795D50`

## Implementation

- Replaced the shared coral/orange accent token with Champagne Rose Gold.
- Updated the Material 3 seed colour so generated theme states use the approved gold family.
- Replaced coral-tinted selected, hover, progress, icon, chart, bookmark, and action states with a champagne-tinted surface and the primary accent.
- Recoloured the prominent gradient feature card from coral/red to Light Champagne, Soft Metallic Gold, and Champagne Rose Gold, with Warm Bronze depth.
- Updated remaining legacy coral accents in Daily Scripture progress and loading indicators.
- Changed the app's primary ink token from near-black to Deep Taupe for a warmer palette.
- Updated welcome-screen wordmark, headings, labels, and controls to use Deep Taupe/Warm Bronze rather than near-black.
- Kept neutral shadows and image scrims as translucent depth effects; these are not accent colours.

## Scope and preservation

The existing navigation, Scripture engines, dashboard layout, Phosphor icon system, welcome video, and responsive desktop/mobile composition are retained. The update is a colour-system refinement, not a rebuild.

## Verification

- Source scan confirms the former shared coral tokens and known coral/red accent literals have been removed from active app source.
- Project manifest and archive integrity are checked.
- Flutter/Dart compilation and runtime visual testing require a Flutter-enabled environment and were not available in this execution environment.
