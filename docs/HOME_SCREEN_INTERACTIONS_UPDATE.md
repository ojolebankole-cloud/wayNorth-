# WAY/NORTH — Windows Home Screen Interaction Update

## Implemented in the supplied project

### Search Scripture
- Replaced the decorative search placeholder with a clickable desktop search control.
- Opens a centered, responsive search layer above the home screen.
- The rest of the interface is dimmed and blurred behind the layer.
- Includes an automatically focused search field, clear action, suggested themes, suggested passages, and live keyword filtering.
- Search matches the bundled KJV sample passages used by the home experience and the verse carousel.

**Scope note:** The project does not currently contain a complete Bible text corpus or a configured Scripture search API. The search interaction is real, but its current searchable content is a local KJV sample index, not all 66 books. A full-Bible search requires adding a licensed Bible corpus or configuring a provider/API and should not be represented as complete until then.

### Notifications
- Replaced the passive notification symbol with a premium circular action button.
- Added a short, restrained bell shake at intervals and whenever the button is tapped.
- Tapping opens a notification information surface.

### More menu
- Replaced the inert three-dot control with a designed WAY/NORTH command menu.
- Added Reading rhythm, Saved passages, Your companion, Appearance & ambience, Search Scripture, and Help & guidance entries.
- Added hover feedback, icon tiles, explanatory subtitles, and a refined panel treatment.

### Profile
- Replaced the generic person glyph with a higher-quality account-circle icon inside a bordered, softly elevated circular control.
- Preserved the existing character/companion picker action.

### Love action
- Replaced the previous character-picker action on the companion heart with a dedicated like state.
- Tapping toggles the heart between outline and filled states.
- The icon's colour animates between ink and WAY/NORTH coral, with a restrained scale pulse.
- Character selection remains available through the portrait and command menu.

### Icon polish
- Updated the top-bar search, notification, menu and profile icons to rounded Material symbols and consistent circular surfaces.
- Added hover states, tooltips, borders and soft elevation for desktop pointer interaction.

## Verification
- Updated widget tests cover the desktop search overlay/filter interaction and command menu opening.
- Source delimiter scan passed.
- Flutter/Dart SDK and Windows build toolchain are not installed in this execution environment. `flutter analyze`, `flutter test`, `flutter build windows`, and live Windows visual verification were therefore not run.
