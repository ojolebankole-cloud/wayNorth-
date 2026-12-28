# WAY/NORTH — Windows Home Experience Phase 2

## Scope delivered in source

This update builds on the supplied `WAYNORTH_Earth_Globe_Font_Desktop_Update-1.zip` project. It does not replace the application or remove its existing assets.

### Desktop home composition
- Rebalanced the lower dashboard row into three connected surfaces: Bible library, recent discovery, and the larger Earth Globe explorer.
- Kept the user-supplied `earth_globe_reference.png` as the image source; it is displayed from the existing asset without editing or recompression.
- Made the globe's Explore control and image open the Scripture Explorer workspace.
- Reworked the study card around current passage, elapsed reading-session time, a 20-minute daily session target, real session-derived progress, status, and quick actions.
- The reading clock starts when the user opens a passage; it no longer counts idle time on the home screen.
- The dark Recent Discovery surface now reflects the current passage and opens it again.
- Added more floating companion information layers and wired age/lifespan and Testament labels to the supplied character catalogue instead of hard-coded labels.

### Navigation and workspace destinations
- Desktop dock destinations now open Journey, Bible, People, and Profile workspaces; Home returns to the dashboard.
- Added workspace surfaces for Saved Passages, Biblical Timeline, Scripture Explorer, Daily Scripture, Reading Insights/Journey, Appearance & Ambience, and Character Connections.
- Bible library lists all 66 canonical book names with chapter counts and selectable chapter references.
- Scripture Explorer presents the supplied globe plus clickable location/reference cards.
- Recent passage references and bookmarks are tracked in application memory for the current running session.

### Scripture search
- Search now supports keyword matching across the bundled KJV sample index, exact quoted phrase matching, recent search terms for the current app process, and tappable passage results.
- Search results open a reading-reference workspace and update the recent-passage list.

## Honest completion status

This is a substantial UI and interaction implementation, but it is **not a fully complete Bible application** and it has not received Windows runtime sign-off.

The supplied project does not contain a complete Bible text database. Therefore:
- The Bible library supports all 66 books and their chapter counts, but the full verse text for all chapters is not available in this ZIP.
- Search is limited to the existing bundled KJV sample passages; it is not a full-Bible search index.
- Selecting a chapter opens a reference workspace, which explicitly explains that full chapter text is not bundled rather than inventing Scripture.
- Daily Scripture currently uses a bundled Psalm 23:1 sample, not a date-rotating devotional feed.
- Reading time and progress are session-only and reset when the application process closes. There is no durable local database or cross-day streak history yet.
- Character catalogue records provide names, roles, portrait paths, testament and selected age notes. They do not provide a verified biography, event graph or relationship dataset, so the Character Connections destination is currently a portrait catalogue rather than a factual relationship graph.
- Timeline entries and location cards are curated navigation aids, not a complete scholarly chronology or map database.
- Profile and Appearance pages are first-pass workspace surfaces; account identity, preference persistence and native Windows title-bar controls are not integrated.

## Verification performed
- Preserved the original project structure and existing assets.
- Verified the supplied Earth Globe PNG remains present and is referenced directly by the UI.
- Verified all 12 bundled font families remain declared in `pubspec.yaml`.
- Verified the Bible book index contains 66 entries.
- Verified character catalogue JSON parses and referenced image files remain in the project.
- Ran source-level delimiter/balance checks and archive integrity checks.

## Verification not performed
- Flutter/Dart SDK is not installed in this execution environment. `flutter pub get`, `dart format`, `flutter analyze`, widget tests, Windows compilation, and visual runtime capture could not be run.
- No claim is made that the app currently compiles or that the Windows visual comparison has passed. Windows build and visual calibration remain required before release approval.
