# WAY/NORTH — Biblical Avatar Asset Library

- Total optimized avatars: **56**
- Existing curated assets retained: **25**
- Newly added images processed: **31**
- Output: WebP, 512 × 512 pixels, quality 86
- `old_testament/` and `new_testament/` contain named character assets.
- `needs_review/` contains one image whose source filename was numeric and did not identify its character.

## Contents
- `asset_manifest.csv`: source filename, character, role, destination and optimization sizes.
- `contact_sheet.jpg`: visual index of all assets.
- `README.md`: integration notes.

## Flutter integration
Copy this folder to:
`<flutter-project>/assets/images/bible_characters/`

Add to `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/images/bible_characters/
```

Example:
`assets/images/bible_characters/old_testament/adam/adam.webp`

**Scope note:** The first uploaded ZIP contains the avatar-library tree, not the complete WAY/NORTH Flutter source project. This package is therefore a completed, organized asset library ready to be inserted into the actual app project.
