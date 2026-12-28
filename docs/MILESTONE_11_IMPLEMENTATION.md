# Milestone 11 — Scripture Engine & Weekly Journey

## Scope delivered
- Added a bundled, curated KJV daily Scripture catalogue (`assets/data/daily_scripture_kjv.json`).
- Added `DailyScriptureEngine`, which generates a Sunday–Saturday collection once per week.
- Hybrid selection randomises verses while avoiding adjacent repeated themes and avoiding references used in retained weekly archives whenever the fresh pool is large enough.
- Daily assignments are persisted with `shared_preferences`; reopening the app does not reshuffle the current week.
- Future dates are inaccessible through `entryForDay` and cannot be marked viewed.
- Previous and current dates are accessible. Viewed state is persisted.
- On local Sunday rollover, the prior collection is archived and a new collection is generated.
- Keeps up to 52 archived weekly collections.
- The data model keeps verse text, reference, translation, theme, date, and viewed state separate from presentation.

## Curated catalogue
The initial bundled catalogue contains 28 KJV verse selections across 14 themes. It is intentionally a curated starter collection, not a claim to contain the complete Bible. The catalogue can be expanded without changing the selection engine. Exact KJV text and references should be reviewed against the project's chosen canonical source before production publication.

## Architecture
- `lib/daily_scripture/daily_scripture_engine.dart`
  - `DailyScriptureVerse`
  - `DailyScriptureEntry`
  - `WeeklyScriptureCollection`
  - `DailyScriptureEngine`
- `assets/data/daily_scripture_kjv.json`
- `test/daily_scripture_engine_test.dart`

The engine uses the device's local calendar for Sunday-to-Saturday boundaries. It does not depend on a network connection after the application assets and preferences are available.

## Integration boundary
This milestone delivers the Scripture and weekly progression foundation. The dashboard hero-card presentation, background-image assignment, editorial composition, and immersive status UI are intentionally scheduled for Milestones 12–15. The existing dashboard and mobile layout are not changed in this milestone.

## Verification
Added automated tests for seven consecutive daily entries, future-day locking, viewed-state updates, persistence across engine instances, unique IDs, and theme variety. Flutter/Dart are not installed in the execution environment, so `flutter analyze` and `flutter test` could not be executed here. Tests are authored but not claimed as passing.
