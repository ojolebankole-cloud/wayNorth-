# WAY/NORTH — Earth Globe & Typography Update

## Scope
This update is based on the supplied `WAYNORTH_Windows_Home_Interactions_Update.zip`, the exact supplied Earth globe PNG, and the supplied font archive. The existing project structure and source assets are retained.

## Earth globe
- Added `assets/images/earth_globe_reference.png` from the user's supplied `1000397647.png`.
- The image was copied byte-for-byte. SHA-256: `d7b275ac3944899ec1d425b510de5e6419c1bd707737210561074f2d8b4a0c58`.
- The desktop home dashboard now uses the enlarged `_LibraryCard` in the lower-left dashboard row, alongside the existing library/device card.
- The globe is rendered with `BoxFit.contain` and high filter quality inside a dark, softly graduated panel so the source image's original black background blends naturally with the card. The image itself is not recoloured, cropped in the source file, retouched, or recompressed.
- The panel was given a larger share of the lower dashboard row and a larger responsive image footprint. The image remains a normal asset, so it stays crisp at desktop scale.
- The previous `earth_globe.webp` asset remains preserved for project compatibility, but this card now points to the new PNG.

## Typography
All 12 font families from the supplied font pack are bundled and registered:
- Manrope
- DMSans
- SpaceGrotesk
- PlayfairDisplay
- Oswald
- Caveat
- DancingScript
- CaacupeOne
- OpenSans
- SmoochSans
- ShadowsIntoLight
- Zeyada

Role assignments:
- Manrope: application-wide UI/body default.
- Space Grotesk: major desktop page heading.
- DM Sans: selected display/heading text.
- Playfair Display: editorial globe-card title.
- Oswald: compact section eyebrow labels.
- Open Sans: supporting descriptive text.
- Smooch Sans: compact metric/section accents.
- Caacupe One: expressive dark-card title.
- Caveat and Dancing Script: restrained handwritten supporting accents.
- Shadows Into Light and Zeyada: small decorative labels only.

The decorative faces are intentionally limited to short accents; long reading content and functional controls retain legible sans-serif typography. All 12 supplied families are registered and used in the interface.

## Validation
- Project archive extracted and rebuilt.
- `pubspec.yaml` parsed successfully as YAML.
- All 12 font declarations point to bundled font files.
- Earth PNG source and bundled copy have identical SHA-256 hashes.
- All project files are included in the cumulative ZIP.
- ZIP CRC/integrity test passed.
- Flutter/Dart compilation and Windows runtime visual verification were not available in this environment (Flutter and Dart SDKs are not installed). Therefore, this package is implementation-complete for the requested source changes but not runtime-certified.
