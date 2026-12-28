# WAY/NORTH — Final Pre-Build Review & Floating Dock Correction

Date: 2026-12-28

## Source reviewed
This update was made directly on the supplied cumulative project archive `WAYNORTH_Live_Weather_Automatic_Location.zip`, preserving the existing WAY/NORTH project and its assets.

## Screenshot finding and correction
The supplied Windows screenshot showed a broad, opaque-looking pale/white band behind the floating bottom navigation deck. The desktop dashboard reserved 100 px at the bottom, leaving a visually empty strip, while the dock dome itself used a nearly opaque white gradient.

Changes:
- Reduced the desktop dashboard's reserved bottom padding from 100 px to 12 px so the page canvas/content continues behind the floating dock rather than ending above it.
- Changed the dome fill to a translucent glass gradient so the underlying app surface remains visible through the deck.
- Kept the curved dome, circular navigation buttons, shadows, selected-state styling, and swipe/roll interaction.
- Added extra scroll-end clearance so the final dashboard content can still be scrolled above the floating deck.

## Weather and location audit/fixes
- Kept Open-Meteo current weather retrieval and Geolocator permission-based location detection.
- Added visible, clickable attribution links for Open-Meteo and OpenStreetMap contributors.
- Changed reverse-geocoding behavior: the app now reverse-geocodes on first location resolution and only retries when the device has moved materially (about 0.01 degrees); routine 30-minute weather refreshes no longer repeatedly call the public Nominatim service.
- Retained coordinates as a fallback if reverse geocoding is unavailable.
- Added `url_launcher` for attribution links.
- Weather continues to refresh every 30 minutes; location/weather refresh can also be triggered manually.
- No location permission is bypassed. If permission is denied, location/weather remain unavailable rather than showing fabricated values.

## Important API terms
Open-Meteo's hosted free API is no-key and limited to non-commercial use under its free plan; weather data attribution is required under CC BY 4.0. The OpenStreetMap Nominatim public endpoint has strict fair-use rules, including an application-identifying User-Agent/Referer, visible attribution, caching, and a maximum of one request per second for the whole application. This app now avoids repeating reverse lookups on routine weather refreshes. Review current provider policies before public deployment or multi-user rollout.

## Static inspection results
- Input ZIP integrity: passed.
- Output ZIP integrity: passed.
- JSON assets: parsed.
- YAML manifest: parsed.
- Referenced animation files: present.
- Source delimiter counts: balanced (a lightweight sanity check, not a Dart analyzer).
- Full project files and existing assets retained.

## Build/test blockers — not claimed as passed
This archive is a source project, but it does not contain generated `windows/` or `web/` platform runner folders. No Flutter or Dart SDK is available in this execution environment. Therefore:
- `flutter pub get` was not run.
- `dart format` / `flutter analyze` were not run.
- Windows desktop build was not run.
- Desktop web build was not run.
- The screenshot was visually inspected, but no post-change runtime screenshot could be captured here.
- Actual Windows/browser location permission and live API requests still need to be exercised on the target machine.

Before building, restore/generate the platform runners from the project root with Flutter (for example, `flutter create --platforms=windows,web .` after backing up the source), then run `flutter pub get`, `flutter analyze`, and the Windows/web builds. Test denied and granted location permissions, offline/network errors, and successful weather responses.

## Scope reminder
This is a final source-level review and targeted correction, not a claim that all broader WAY/NORTH roadmap features are complete. Biblical Timeline, Scripture Geography Explorer, and Audio Bible Studio remain excluded from this current phase per the agreed scope.
