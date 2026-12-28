# Milestone 14 — Immersive Weekly Scripture Status

## Delivered

Milestone 14 adds a full-screen, seven-day Scripture status experience and connects it to the existing Daily Scripture engines.

### Entry points
- The WAY/NORTH command menu's **Daily Scripture** item opens `DailyScriptureStatusScreen`.
- The existing Daily Scripture workspace panel now offers an **Open Scripture status** action.
- Dashboard hero-card integration remains part of Milestone 15, as defined by the project roadmap.

### Weekly navigation
- Seven Sunday-to-Saturday day segments are displayed with full weekday labels.
- The current day opens automatically.
- Previous and current days are accessible; future days remain locked.
- Tap a day segment, tap the left/right side of the artwork, or swipe horizontally to navigate.
- A future-day attempt produces a restrained locked-state snackbar and does not reveal its verse.
- The weekly progress count reports days reached, not a devotional score.

### Editorial artwork and motion
- The screen composes each accessible verse with its persisted photograph and persisted editorial composition.
- The 16 composition families supply their own transition timing and directional movement treatment.
- The artwork uses a restrained ambient image drift, disabled when the operating system requests reduced motion.
- Scripture text is passed unchanged from the stored verse to the editorial renderer; styling and layout do not rewrite the wording.

### Viewed state and archives
- Opening an accessible current-week verse marks it viewed using the existing persisted weekly engine.
- Viewed state survives application restarts.
- Previous completed weeks are listed in a bottom-sheet archive and can be reopened.
- Archived verses are read-only; returning to the current week restores today's selection.
- Archive storage remains capped at 52 completed weeks by the existing weekly engine.

## Files
- `lib/daily_scripture/daily_scripture_status_screen.dart` — full-screen experience, day navigation, progress, archive picker, and transitions.
- `lib/main.dart` — Daily Scripture entry-point integration and workspace launch action.
- `lib/daily_scripture/scripture_editorial_artwork.dart` — removed a duplicate local declaration that would prevent compilation.
- `test/daily_scripture_engine_test.dart` — added viewed-state persistence and reached-day count coverage.

## Verification status
- Source and project structure inspected.
- Flutter asset JSON and YAML validation performed in packaging environment.
- ZIP integrity and SHA-256 manifest checked.
- Flutter analyzer, Flutter tests, desktop/mobile builds, and live visual verification were not run because Flutter/Dart SDKs were unavailable in the environment. Run `flutter pub get`, `flutter analyze`, and `flutter test` in a Flutter-enabled environment before release.

## Scope note
The Verse of the Day dashboard hero card is intentionally integrated in Milestone 15. Milestone 14 provides working immersive status entry points through the command menu and Daily Scripture workspace panel.
