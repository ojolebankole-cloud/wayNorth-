# WAY/NORTH — Milestone 32: Cross-Platform Application Icons

## Objective

Deploy the approved geometric WAY/NORTH symbol as the application identity on Android, iOS, Windows and the web, while keeping the mark optically centred and deliberately smaller than the full icon canvas.

## Icon composition and sizing

- The exact Milestone 31 master remains `assets/brand/waynorth_logo.png`; it is not modified.
- Platform exports use a solid black square field and the original warm peach/copper symbol.
- The full symbol is centred as a single composition. It is scaled to approximately 70% of the square canvas width for standard icons, leaving generous black breathing room. This is intentional: the original artwork is unusually wide, so sizing it edge-to-edge would make the mark feel oversized and risk platform-mask cropping.
- Android adaptive and web maskable foregrounds use a more conservative 64% and 62% width respectively.
- No wordmark, border, shadow, gradient, additional symbol, recolouring or geometric redraw is introduced.
- The source artwork's black background is retained on all final square app-icon exports. The Android adaptive foreground is the only transparent export; its original copper symbol pixels are preserved over the separate black adaptive background.

## Android

Checked-in source resources are under `platform_icons/android/res/`:

- Standard launcher PNGs at mdpi, hdpi, xhdpi, xxhdpi and xxxhdpi.
- Matching round-launcher PNGs.
- Android 8+ adaptive icon definitions for standard and round launcher names.
- A transparent, optically padded foreground and a dedicated pure-black background colour resource.

The integration script copies these into the generated `android/app/src/main/res/` tree and checks that the generated manifest uses `@mipmap/ic_launcher`.

## iOS

`platform_icons/ios/AppIcon.appiconset/` contains an Xcode asset catalog with 18 image entries, covering the standard iPhone and iPad point/scale combinations plus the 1024 × 1024 App Store icon. All icons have opaque black backgrounds and the same centred, padded symbol. The integration script installs the complete asset catalog into `ios/Runner/Assets.xcassets/AppIcon.appiconset` after Flutter creates the iOS runner.

The project continues to produce an unsigned iOS build in CI; code signing and distribution credentials are outside this milestone.

## Windows

`platform_icons/windows/app_icon.ico` is a multi-resolution ICO containing 16, 24, 32, 48, 64, 128 and 256 pixel representations. It is copied to the standard generated Flutter runner resource location `windows/runner/resources/app_icon.ico`. The integration script verifies that `Runner.rc` references that resource.

## Website and PWA

The web directory now contains:

- `favicon.ico` with 16, 32 and 48 pixel representations.
- `favicon.png` and `apple-touch-icon.png`.
- Standard 192 and 512 pixel PWA icons.
- Dedicated 192 and 512 pixel maskable PWA icons with additional safe-area padding.
- `manifest.json` with the WAY/NORTH name, app description, standalone display mode and icon declarations.
- `web/index.html` links for browser favicon, Apple touch icon and web manifest.

The existing page title, description, viewport/zoom settings and light page theme colour are preserved. The PWA's install splash background is black to match the new icon field.

## Generated native folders and CI integration

The repository intentionally does not check in generated Android, iOS or Windows platform scaffolding. GitHub Actions runs `flutter create` for the requested target before building. Therefore, platform icon source files are versioned under `platform_icons/` and installed after scaffolding by:

`python scripts/apply_platform_icons.py --platform <android|ios|windows|web|all>`

The script uses only the Python standard library. It is invoked in the cross-platform verification job and in each corresponding platform build job, so icon integration is not dependent on generated folders being committed.

## Validation performed in this environment

- Verified every generated PNG and ICO can be opened by the image decoder.
- Verified all 18 iOS asset-catalog entries exist and match their declared pixel dimensions.
- Verified the Windows ICO contains the requested multi-resolution entries.
- Verified the web manifest parses as JSON and declares both ordinary and maskable icons.
- Ran the web icon integration/manifest validation successfully.
- Reviewed the workflow changes to ensure icon installation follows `flutter create` in each platform job.
- Confirmed the Milestone 31 master asset and Dart welcome-screen implementation were not changed in this milestone.
- Refreshed checksum entries for the new resources and changed integration files. The checksum file still reports the same 13 inherited mismatches already identified in the Milestone 31 hand-off; all 13 are unrelated files and were not edited in this milestone.

## Validation not claimed

Flutter/Dart SDK is not installed in this execution environment. Native platform scaffolding could not be generated here, and Flutter analysis, tests, Android/iOS/Windows compilation, browser rendering and physical-device launcher checks were not run. Those checks are wired into GitHub Actions where the SDKs and native build environments are available. The script's Android/iOS/Windows copy paths were source-reviewed; they have not been executed against freshly generated Flutter platform folders in this environment.

## Scope preservation

No Dart application logic, screen layout, app identifier, bundle identifier, navigation, Scripture functionality, database/persistence behaviour, dependencies or existing Phosphor interface icons were changed. This milestone only adds platform icon assets, a small standard-library integration script, web icon metadata and CI steps.

**Milestone 32 implementation: complete at source/configuration level; native build and device verification remain CI/device gates.**
