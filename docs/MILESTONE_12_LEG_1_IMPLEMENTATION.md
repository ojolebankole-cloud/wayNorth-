# Milestone 12 — Photography Engine (Complete; supersedes Leg 1 only)

## Delivery scope

Milestone 12 now includes the original 20 WAY/NORTH background photographs plus **all 39 images supplied for Leg 2**, for a total of **59 distinct WebP photographs**. All 39 uploaded files were included; none were intentionally omitted. The 39-image upload is a separate addition to the original 20-image collection, with no filename overlap.

The photographs are stored in `assets/images/journey_slideshow/`. Existing 20 image files were preserved. The supplied WebP files were copied into the same asset collection without re-encoding, so their already-optimised image data remains intact.

## Collection profile

- Total photographs: 59
- Original bundled photographs: 20
- User-supplied photographs: 39
- Portrait and landscape orientations are both represented.
- Asset format: WebP
- Total size of the 39-image upload: approximately 3.23 MB (uncompressed ZIP payload; the images themselves are already compressed WebP).
- The new 39 images range from 719×1280 to 1920×1281 pixels; exact dimensions for every asset are stored in the JSON catalogue. (The catalogue is authoritative.)

## Metadata model

`assets/data/daily_scripture_photography.json` is schema version 2 and contains 59 unique records. Each record includes:

- stable photo ID and exact Flutter asset path;
- actual pixel width, height and derived orientation;
- measured representative palette extracted from the image;
- brightness classification from image luminance;
- editorial subject tags and approximate focal/subject position;
- candidate negative-space regions and suggested Scripture text zones;
- contrast-treatment guidance;
- mood tags;
- visual-density and colour-temperature art-direction hints;
- normalized focal-point coordinates;
- metadata confidence marker.

The palette and luminance fields are computed from the supplied pixels. Subject labels, focal positions, moods and text-safe regions are editorial classifications based on the images. They are useful composition guidance, not computer-vision segmentation or guaranteed empty areas. A later composition renderer must re-check the final crop, text length and contrast, and add a scrim when necessary.

## Photography Engine

`lib/daily_scripture/daily_scripture_photography_engine.dart` now supports:

1. Typed metadata loading for the full 59-image catalogue.
2. Validation of unique IDs, asset paths' metadata, dimensions, orientation, focal coordinates and non-empty safe-zone hints.
3. Portrait/landscape preference scoring.
4. Preferred text-zone and negative-space matching.
5. Long-passage preference for more open, visually quiet images.
6. Mood matching as a soft preference, not a strict filter.
7. A six-day recent-image avoidance penalty to encourage variety.
8. Deterministic tie-breaking across a small top-scoring pool.
9. Persistent `day + verse ID → photo ID` assignments through SharedPreferences.

A persisted assignment is returned before scoring. This is important: adding photographs later will not silently change an already assigned verse's image. The 59-image library can be extended by appending new records with new IDs and exact asset paths.

## Integration boundary

This milestone completes the photography data and selection layer. It does not add the dashboard hero card, weekly full-screen status viewer or final editorial layouts; those remain Milestones 13–15. It does not change the separate mobile dashboard layout.

The Milestone 14 renderer should call `photoFor` with the assigned date and verse ID, plus the composition engine's preferred orientation, text zone, verse length and optional mood tags. Use `photoById` to resolve a previously stored photo assignment.

## Tests added / updated

`test/daily_scripture_photography_engine_test.dart` now covers:
- 59 unique catalogue records;
- required metadata and normalized focal coordinates;
- presence of the original 20 plus 39 supplied additions;
- preferred orientation and text-safe zone scoring;
- stable photo assignment across engine restarts;
- separate assignments for different daily verse keys.

## Validation performed for this delivery

- Both uploaded ZIP archives opened successfully and passed ZIP integrity checks.
- All 39 files in the supplied WebP archive were extracted and included.
- All 59 catalogue asset paths resolve to real files.
- Every image's actual dimensions were read from the image file and matched to catalogue metadata.
- All 59 photo IDs are unique.
- All 59 records contain non-empty text zones and negative-space guidance.
- JSON catalogue parsed successfully.
- `pubspec.yaml` parsed successfully.
- Asset inventory and project archive integrity checked.
- SHA-256 manifest regenerated and checked against the packaged project.

Flutter/Dart SDK was not available in the implementation environment. Therefore `flutter analyze`, `flutter test`, desktop/mobile builds and live visual rendering were not executed. The tests are included but are not represented as having run. No runtime or screenshot verification is claimed.

## Provenance note

The 39 added images were supplied by the user. This implementation does not independently verify external stock-photo licensing or source attribution. Preserve any required attribution/license records associated with the original downloads if applicable.
