# WAY/NORTH — Milestone 20
## Desktop experience polish, performance guardrails and quality assurance

**Baseline:** Approved Milestone 19 — Immersive Scripture Experience  
**Target platforms:** Windows desktop application and Flutter Web at desktop widths  
**Out of scope:** Android, iPhone/iOS and mobile-web redesign or mobile-specific animation changes

## Delivery summary

Milestone 20 closes the desktop motion programme with a quality-focused pass. It does not redesign the dashboard or introduce new visual assets/dependencies.

### Implemented in this milestone

1. **Lifecycle-aware ambient motion**
   - The desktop atmosphere observes application lifecycle changes.
   - Its repeating controller stops while the app is paused, inactive or detached, and resumes when the app is active.
   - Reduced-motion preference stops the ambient controller and holds a stable phase.
   - Decorative painting remains pointer-transparent and excluded from semantics.

2. **Safer delayed reveals**
   - Stagger timers are cancellable when their widget is disposed.
   - Delayed reveals do not start while the app is backgrounded.
   - Reveal controllers stop on lifecycle suspension and resume from their current progress.
   - Existing duration, curve, layout and reduced-motion behaviour remain intact.

3. **Regression guardrails**
   - Added `test/waynorth_milestone_20_quality_test.dart`.
   - Covers motion timing hierarchy, reduced-motion hover behaviour, preservation of press target callbacks, and decorative atmosphere hit-testing/semantics isolation.

4. **Desktop-only boundary**
   - No changes were made to `lib/main.dart`, the mobile dashboard, Scripture data, weekly assignment rules, character catalogue, editorial composition definitions, or image assets.
   - No package dependencies were added.
   - Existing desktop breakpoints and Milestones 16–19 components remain the basis of the experience.

## Performance and quality review

The milestone focuses on avoiding needless work rather than adding more continuous effects:

- Ambient animation is suspended when the application is not active.
- The atmosphere remains in its own repaint boundary.
- Its painter only repaints as its phase changes.
- Decorative content ignores pointer input and accessibility semantics.
- Delayed reveal timers are cancelled on disposal.
- Existing motion durations and subtle scale/translation values are retained.
- No new network assets, animation packages, or large image assets are introduced.

## Verification performed in this environment

- Opened and inspected the supplied Milestone 19 archive before editing.
- Confirmed the project source and existing Milestone 16–19 tests are present.
- Validated `pubspec.yaml` parsing.
- Validated all JSON assets.
- Verified every declared Flutter asset path resolves to an existing file/directory.
- Checked archive integrity after packaging.
- Generated a fresh SHA-256 manifest for project files.
- Added Milestone 20 regression tests.

## Verification not performed

The Dart and Flutter SDKs are not installed in this execution environment. Therefore these commands have **not** been run, and no runtime pass is claimed:

```bash
flutter pub get
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build windows
flutter build web
```

Runtime frame-time profiling, Windows interaction testing, browser testing and screenshot comparison also remain outstanding.

## Recommended desktop verification matrix

Run the project on both Windows and desktop Chrome/Edge at:

- 1024 × 768
- 1280 × 720
- 1366 × 768
- 1600 × 900
- 1920 × 1080

Check:

- Initial dashboard entrance and stagger order.
- Hover and press feedback.
- Navigation and workspace transitions.
- All Daily Scripture composition families.
- Day selection, archive selection and return-to-current-week.
- Reduced-motion preference.
- App minimise/restore and browser tab background/foreground.
- Resize behaviour and overflow.
- Keyboard focus and activation.
- Scripture legibility throughout transitions.

## Acceptance notes

Milestone 20 is source-upgraded and packaged. It is not labelled runtime-verified until the Flutter analysis, test suite, Windows build, Web build and live visual checks above have been completed on a Flutter-enabled environment.
