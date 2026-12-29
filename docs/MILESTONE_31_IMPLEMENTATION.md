# WAY/NORTH — Milestone 31: Official Brand Replacement

## Objective
Replace the previous compass brand image with the user-approved geometric WAY/NORTH logo while preserving the existing Flutter application experience.

## Master brand asset
- Added `assets/brand/waynorth_logo.png` using the exact supplied image.
- Preserved the source image's square dimensions, black background, warm peach/copper symbol, geometry, proportions and original pixel content.
- No redraw, crop, recolour, rotation, padding change or other image transformation was applied.
- The existing `assets/brand/` directory is already declared in `pubspec.yaml`, so no asset declaration or dependency change was necessary.

## Welcome screen migration
- Updated the `_Header` widget in `lib/welcome/waynorth_welcome_screen.dart` to load `assets/brand/waynorth_logo.png`.
- Preserved the existing desktop/mobile dimensions (29px and 31px), `BoxFit.contain`, header padding, wordmark, spacing, responsive layout, animations and navigation.
- Added high-quality image filtering for the small rendered logo and excluded the decorative image from semantics because the adjacent WAY/NORTH wordmark already supplies the brand name to assistive technology.
- No other welcome-screen content or behaviour was changed.

## Old compass asset removal and audit
- Removed `assets/brand/waynorth_compass_logo.png` after migrating its only application-code reference.
- Audited project source, configuration, tests, web files and documentation for the old asset path/name.
- No remaining application-code references to the old brand image were found.
- Existing Phosphor compass icons in `lib/core/waynorth_icons.dart` and `lib/main.dart` remain intentionally unchanged. They are interface/navigation icons, not the retired brand image.
- Updated `docs/SHA256SUMS.txt` to remove the retired asset entry and record the new logo and milestone artifacts.

## Scope preservation
- No Flutter dependencies were added or upgraded.
- No platform identifiers, app names, routes, navigation, Scripture features, dashboard logic, data, persistence, icon system or unrelated visual components were changed.
- Platform launcher icons, website favicon/PWA icons and Windows/iOS native icon resources are intentionally outside Milestone 31 and belong to Milestone 32.

## Validation
- Source-level audit confirms the welcome header references the new master asset and no source/configuration references the retired asset path.
- The new PNG was verified as a readable 1536 × 1536 RGB image.
- `pubspec.yaml` already includes `assets/brand/`.
- Flutter analyze, tests and builds were not run because the Flutter SDK is not installed in this execution environment.
