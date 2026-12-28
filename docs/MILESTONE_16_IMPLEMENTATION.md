# Milestone 16 — Desktop Motion Foundation & Living Interface

## Scope

Milestone 16 establishes the shared motion language for the WAY/NORTH desktop experience. The target is the Windows application and desktop-width Flutter Web experience. Android, iPhone/iOS, and mobile-web layouts are explicitly out of scope. The existing desktop composition, typography, colour palette, card order, portrait assets, navigation structure, Scripture engines, and all established product behaviour are preserved.

## Motion foundation

Added `lib/core/motion/waynorth_motion.dart` as the central motion token source. It defines the shared curves, interaction/entrance durations, stagger interval, ambient cycle, hover lift, hover scale, and press scale. This keeps new desktop motion consistent and gives later milestones a single place to tune the motion language.

Added `lib/widgets/waynorth_desktop_motion.dart` with four reusable primitives:

- `WayNorthDesktopReveal`: one-shot fade, subtle directional translation, and near-imperceptible scale reveal, with configurable delay and duration.
- `WayNorthDesktopHover`: restrained pointer hover lift and scale; it does not intercept or replace the child's interaction handling.
- `WayNorthDesktopPressFeedback`: pointer press compression using a `Listener`, preserving the child's existing gesture and semantic behaviour.
- `WayNorthDesktopAtmosphere`: very low-contrast, slow-moving ambient light fields behind the desktop canvas. It ignores pointer input and respects reduced-motion settings.

All primitives check `MediaQuery.disableAnimations`. Reduced-motion users receive stable content without the new reveal, hover, press, or ambient motion.

## Desktop integration

The desktop home screen now uses a coordinated entrance rhythm:

1. Top toolbar.
2. Welcome and live-context strip.
3. Main workspace composition.
4. Scripture study surface and supporting cards, with restrained stagger.
5. Biblical Companion composition.
6. Living Insights.
7. Verse of the Day hero.

The existing desktop workspace's wide 56:44 split and narrow-desktop stacked arrangement remain unchanged. The existing card widgets, content, and visual treatments are retained; hover/reveal wrappers provide motion without replacing their underlying implementations. The mobile dashboard branch is not wrapped in the new desktop motion widgets and its source implementation was not modified.

## Performance and lifecycle

- Each reveal owns and disposes one short-lived controller.
- Ambient animation is isolated in a dedicated stateful widget and its controller is disposed with that widget.
- Decorative ambient painting ignores pointer events and semantics.
- Existing card controllers and Lottie assets are reused rather than duplicated.
- No new runtime dependencies or network requests were introduced.
- The atmosphere is deliberately low contrast so it does not compete with Scripture, portrait artwork, or dashboard information.

## Files changed

- `lib/core/motion/waynorth_motion.dart` — central motion tokens.
- `lib/widgets/waynorth_desktop_motion.dart` — reusable desktop reveal, hover, press, and atmosphere primitives.
- `lib/main.dart` — desktop-only integration of the motion foundation.
- `test/waynorth_desktop_motion_test.dart` — motion token and reduced-motion/reveal widget tests.
- `docs/MILESTONE_16_IMPLEMENTATION.md` — this implementation record.
- `docs/SHA256SUMS.txt` — regenerated source manifest.

## Verification status

Source-level review and archive integrity checks were performed. The implementation environment does not contain the Flutter or Dart SDK (`flutter` and `dart` commands are unavailable), so `flutter analyze`, `flutter test`, Windows build, desktop-web build, and live screenshot/interaction verification could not be executed here. The new tests are included but must be run in a Flutter-enabled environment. No claim of runtime or frame-rate verification is made.

## Required runtime acceptance

Run from the project root:

```bash
flutter pub get
flutter analyze
flutter test
flutter build windows
flutter build web
```

Then inspect at 1024×768, 1280×720, 1366×768, 1600×900, and 1920×1080. Confirm the desktop toolbar, welcome strip, two-column composition, narrow-desktop stack, floating navigation clearance, and Daily Scripture hero retain their existing layout. Verify mouse hover/exit, pointer press/release, keyboard navigation, reduced-motion settings, and window resizing. Also open the mobile dashboard once as a regression check and confirm it has not acquired the new desktop reveal/hover wrappers.
