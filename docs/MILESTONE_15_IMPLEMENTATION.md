# Milestone 15 — Dashboard Integration, Final Polish & Verification

## Scope and preservation rule

This milestone targets the Windows/Desktop dashboard only, in accordance with the project handover. The existing mobile dashboard implementation was not modified. The established desktop dashboard sections, card designs, top bar, welcome strip, workspace composition, and navigation deck were preserved. The new Verse of the Day feature is appended as the final element in the desktop home-screen scroll content, after the existing Living Insights strip.

## Dashboard hero

`lib/daily_scripture/daily_scripture_hero.dart` adds the desktop-only Verse of the Day hero. It includes:

- A full-bleed photograph selected by the existing photography engine.
- The exact current daily Scripture text, reference, and translation.
- The persisted editorial composition family from the composition engine.
- Current date and Sunday-to-Saturday position identity.
- A clear interaction affordance, hover lift/shadow response, and pressed ink feedback.
- A restrained supporting note explaining that future days unlock as the week unfolds.
- Loading and unavailable states that do not fabricate verse content.

The card is intentionally the final dashboard content element. It is not inserted into or used to replace any existing dashboard card.

## Synchronisation contract

The hero and immersive status screen use independent engine instances backed by the same persisted assignment keys. For a given local day and verse ID:

1. The Scripture engine supplies the same persisted verse and reference.
2. The photography engine returns the same persisted photo ID.
3. The composition engine returns the same persisted composition family ID.
4. Responsive composition plans may recalculate dimensions for the available viewport, but the editorial family and content identity remain stable.
5. Tapping the hero opens `DailyScriptureStatusScreen`, which automatically selects the current day's entry.

The hero does not generate a second verse or choose a separate photograph. It reuses the existing daily assignment.

## Performance and offline behaviour

- The 59 WebP photographs remain bundled application assets and are available offline.
- Scripture catalogue, photography metadata, composition definitions, and font assets are bundled locally.
- The hero precaches its selected image after resolving the daily assignment.
- Flutter's normal asset image cache is used; no duplicate image copies are created.
- Daily assignments remain in SharedPreferences, avoiding repeat selection and layout-family drift after restart.
- The hero uses bounded desktop artwork dimensions and a reduced-motion-aware composition plan.
- No network request is required to render the daily Scripture edition. Existing weather/location networking is unchanged.

## Files changed

- `lib/main.dart` — imports and appends the hero as the last desktop dashboard element only.
- `lib/daily_scripture/daily_scripture_hero.dart` — new dashboard hero and shared-engine integration.
- `test/daily_scripture_dashboard_sync_test.dart` — checks persisted photo/composition identity across independent dashboard/status engine instances and confirms line-break layout preserves wording.
- `docs/MILESTONE_15_IMPLEMENTATION.md` — this implementation record.
- `docs/WAYNORTH_DAILY_SCRIPTURE_ARCHITECTURE.md` — final integration notes.
- `docs/SHA256SUMS.txt` — regenerated source manifest.

## Verification status

Static packaging checks performed in the available environment:

- Project YAML parsed successfully.
- Scripture catalogue and photography catalogue JSON parsed successfully.
- All 59 registered photograph assets exist and decode as WebP images.
- All bundled daily Scripture images remain under the declared asset directory.
- New source/test/document files are included in the project archive.
- SHA-256 manifest regenerated and checked.
- ZIP archive integrity checked.

Not performed: `flutter analyze`, `flutter test`, Windows desktop build, web build, runtime screenshot review, interactive hover testing, or live overflow inspection. Flutter/Dart SDKs are not installed in this environment. The test suite includes existing engine coverage plus the new dashboard/status assignment synchronization test; these tests still need execution in a Flutter-enabled environment.

## Final verification checklist for a Flutter-enabled environment

Run:

```bash
flutter pub get
flutter analyze
flutter test
flutter build windows
```

Then manually verify at narrow and wide desktop window sizes:

- The existing dashboard sections render in their original order and appearance.
- Verse of the Day is the last home-screen element.
- The hero verse, reference, photo, and composition match the immersive status screen.
- The current day opens automatically; future days remain locked.
- The hero image and typography do not overflow at supported desktop widths.
- Hover, press, navigation, and reduced-motion behaviour are restrained.
- Existing mobile layout and behaviour remain unchanged.
