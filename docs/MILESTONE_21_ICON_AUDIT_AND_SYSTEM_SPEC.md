# WAY/NORTH — Milestone 21
## Application-wide icon audit and Phosphor design-system specification

**Baseline inspected:** `WAYNORTH-Milestone-20-Desktop-Experience-Final-Polish.zip`  
**Scope:** Complete source-level icon inventory and design-system specification for the existing Flutter app.  
**Relationship to Milestone 22:** This milestone establishes the verified migration map and acceptance rules. Milestone 22 performs the Phosphor implementation and visual replacement.

## 1. Executive result

The Milestone 20 archive was opened and inspected before planning the icon migration. The ZIP integrity check passed. The project is a Flutter application, not a React Native project, so the migration must use the Flutter Phosphor package/API rather than web/React icon components.

The audit found:

- **82 distinct Material icon identifiers** in production Dart source.
- **138 production icon references** across `lib/main.dart` and the two Daily Scripture presentation files.
- **1 additional icon reference** in `test/widget_test.dart`.
- **No Phosphor dependency** in `pubspec.yaml`.
- Icon usage is concentrated in the large `lib/main.dart` file, with smaller groups in the Daily Scripture hero and status screen.
- Existing reusable icon-bearing APIs use Flutter `IconData`, which means the migration must update those shared interfaces carefully rather than performing blind text replacement.
- Weather, location, Scripture, navigation, search, profile, favourite, bookmark, status and menu icon families are all represented.

This is an audit/specification milestone. No production icon was replaced in this pass; preserving the approved Milestone 20 appearance until the mapped Milestone 22 migration avoids a half-migrated interface.

## 2. Source coverage

| Source | Material icon references | Notes |
|---|---:|---|
| `lib/main.dart` | 125 | Main application surfaces, desktop/mobile branches, menus, search, cards and controls |
| `lib/daily_scripture/daily_scripture_hero.dart` | 3 | Daily Scripture hero |
| `lib/daily_scripture/daily_scripture_status_screen.dart` | 10 | Scripture status, archive, day navigation and controls |
| `test/widget_test.dart` | 1 | Test fixture/reference |
| **Total** | **139** | **138 production + 1 test** |

The 82 unique production icon identifiers are inventoried in `MILESTONE_21_ICON_INVENTORY.csv`, including occurrence counts and exact source locations.

## 3. Icon-system decision

**Primary library: Phosphor Icons for Flutter.**

The app will use one icon family. Material icons should not remain as a parallel default set after Milestone 22, except where an explicitly documented platform-native control is required and visually justified.

### Weight policy

| Phosphor weight | Intended use |
|---|---|
| Regular | Default/inactive interface icons |
| Fill | Selected, active, saved or toggled-on states |
| Duotone | Limited feature emphasis and editorial accents |
| Bold | Rare high-emphasis controls only |

Do not mix weights arbitrarily within a single control group. Weight changes must communicate state, not decoration.

### Visual tokens to establish in Milestone 22

- Standard inline icon: 16–18 logical px.
- Compact metadata icon: 12–14 logical px.
- Primary action / toolbar icon: 18–22 logical px.
- Prominent feature icon: 24–32 logical px, only where the current layout already provides that emphasis.
- Keep existing hit areas; icon glyph size must not shrink the tappable/focusable target.
- Optical alignment should be checked against adjacent text, not assumed from equal bounding boxes.
- Use the existing WAY/NORTH coral, ink, muted-grey and surface palette. Do not add a new icon-only colour palette.
- Active/inactive contrast must remain legible in both light and dark surfaces.

These are starting tokens, not permission to resize established layouts indiscriminately. The current component geometry remains the baseline.

## 4. Migration map

### Navigation and directional controls
Map home, explore, back, forward, chevrons, outward arrows and horizontal swap controls to their semantically equivalent Phosphor glyphs. Use one directional family consistently; avoid mixing `arrow`, `caret` and `chevron` metaphors for the same hierarchy level.

### Scripture and reading
Use book-open / book / bookmark / bookmarks glyphs according to meaning:
- Open book for reading and Scripture destinations.
- Bookmark for a single saved passage or toggle.
- Bookmarks for a saved collection.
- Add/remove variants only when the action truly adds or removes a saved item.

### Search and discovery
Use one magnifying-glass family for search entry, with a distinct magnifying-glass-plus/advanced-search treatment only when the control genuinely performs a different action. Keep clear buttons as close icons.

### People and account
Use person for an individual, users for a group, and user-circle only for account/profile identity. Avoid using a generic person glyph for unrelated companion/character concepts when a more fitting Phosphor symbol exists.

### Actions and status
Use consistent close, check, heart, dots, refresh, clock, calendar, history, info and flag glyphs. State pairs (favourite on/off, bookmark on/off) must use matching geometry and switch Regular ↔ Fill where appropriate.

### Reflection and inspiration
Use sparkle/sparkles, lightbulb, leaf/plant, shield, palette and lightning glyphs sparingly. Do not use sparkle as a generic replacement for every spiritual or AI-related concept.

### Insights and media
Use chart/graph, waveform/equalizer, play, shuffle and timer glyphs. Preserve the distinction between playback actions and analytics.

### Weather and location
Use sun, cloud, cloud-rain, cloud-lightning, cloud-snow and map-pin/location glyphs. Weather code mapping must preserve the existing conditions and not be changed as part of icon migration.

## 5. Architecture required for Milestone 22

The existing source includes generic `IconData`-based helper widgets and parameters. Milestone 22 should introduce a small central icon layer in the current project structure, with names adapted to existing conventions:

- `WayNorthIcon` — common size, colour, semantic and weight defaults.
- `WayNorthIconTokens` — named size tokens and any shared visual defaults.
- `WayNorthIconCatalog` — semantic mapping for app concepts, not raw Material icon names.
- `WayNorthAnimatedIcon` — only for a small set of meaningful state transitions; static icon rendering remains the default.

Do not create a huge abstraction framework. The central layer should make icon choices consistent while keeping normal Flutter widget code readable.

Use explicit semantic names such as `scripture`, `bookmark`, `search`, `profile`, `history`, `weatherSunny`, `weatherRain`, `play`, `close`, and `more`. Reusable components should accept semantic icon identifiers or the new wrapper type rather than leaking Material `IconData` throughout the application.

Before implementation, confirm the selected `phosphor_flutter` package version and the actual symbols/weight API against its installed package documentation. Do not guess glyph names or package API signatures.

## 6. Motion rules

Motion should be selective and state-driven:

- Tap feedback: use the existing WAY/NORTH press feedback and motion tokens.
- Favourite/bookmark: a short, restrained state change; no repeated looping.
- Search/close: a compact morph or cross-fade.
- Navigation: selected-state weight/fill change with a subtle transition.
- Expand/collapse: animate only when the icon communicates the expansion state.
- Decorative/metadata icons: remain static.
- Respect `MediaQuery.disableAnimations`.
- Do not add an animation controller to every icon. Prefer implicit transitions or a shared small primitive where suitable.

No icon animation may intercept or replace the existing callback, semantics, keyboard activation or hit target.

## 7. Preservation boundaries

Milestone 22 must preserve:

- WAY/NORTH logo, brand identity and warm/coral visual language.
- Existing screen layouts, typography, content and card composition.
- Separate mobile and desktop dashboard presentation.
- Scripture data, reading logic, weekly availability and archive rules.
- Existing weather condition mapping and location behaviour.
- Navigation destinations and all button callbacks.
- Existing desktop motion and reduced-motion behaviour.

The migration is a visual-system upgrade, not a redesign or a feature rewrite.

## 8. Milestone 22 acceptance gates

1. All 82 inventoried Material icon identifiers are reviewed and mapped or explicitly retained with a written reason.
2. No accidental Material icon remains in production UI.
3. Every Phosphor symbol used compiles against the pinned Flutter package version.
4. All active/inactive pairs are visually coherent.
5. No icon-only button loses tooltip, label, semantic role or keyboard focus.
6. Existing tap targets and callback behaviour are preserved.
7. Light and dark surfaces remain legible.
8. Mobile and desktop branches are both checked.
9. Reduced-motion users receive non-animated state changes.
10. `dart format`, `flutter analyze`, `flutter test`, Windows build and Web build pass in a Flutter-enabled environment.
11. Visual checks cover narrow mobile, wide mobile, tablet/narrow desktop and desktop breakpoints.
12. The final report distinguishes source checks from actual runtime/build verification.

## 9. Honest verification status

Performed during Milestone 21:

- Opened the exact uploaded Milestone 20 ZIP.
- Verified ZIP integrity (`testzip` returned no corrupt entry).
- Inspected the project README, `pubspec.yaml`, Milestone 19 and Milestone 20 implementation records.
- Enumerated Dart source files and every `Icons.*` reference.
- Counted unique identifiers and occurrences.
- Recorded exact source file and line locations in the CSV inventory.
- Confirmed the current dependency manifest does not yet include Phosphor.

Not performed:

- Flutter/Dart compilation or test execution.
- Runtime screenshots or physical-device checks.
- Phosphor package installation.
- Icon replacement (reserved for Milestone 22).

The environment used for this pass does not have the Flutter/Dart SDK available, so no build, analyzer or runtime success is claimed.

## 10. Milestone 21 completion

**Milestone 21 source audit and migration specification: COMPLETE.**

The next implementation step is Milestone 22: install the verified Flutter Phosphor dependency, create the small central icon layer, migrate the audited surfaces in controlled groups, add focused widget tests, and run the available verification gates without changing the established product design.
