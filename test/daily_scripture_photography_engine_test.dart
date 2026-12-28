import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waynorth_home_experience/daily_scripture/daily_scripture_photography_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ScripturePhoto photo({
    required String id,
    required String orientation,
    required List<String> zones,
    required List<String> negative,
  }) => ScripturePhoto(
        id: id,
        asset: 'assets/images/journey_slideshow/$id.webp',
        width: orientation == 'portrait' ? 1000 : 1600,
        height: orientation == 'portrait' ? 1600 : 1000,
        orientation: orientation,
        brightness: 'dark',
        palette: const ['#111111', '#EEEEEE'],
        subjects: const ['landscape'],
        subjectPosition: 'lower-centre',
        negativeSpace: negative,
        textZones: zones,
        contrastTreatment: 'light-text',
        mood: const ['peaceful'],
      );

  final photos = [
    photo(id: 'portrait-top', orientation: 'portrait', zones: ['upper-centre'], negative: ['upper-centre']),
    photo(id: 'landscape-left', orientation: 'landscape', zones: ['left'], negative: ['left']),
    photo(id: 'portrait-right', orientation: 'portrait', zones: ['right'], negative: ['right']),
  ];

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('catalogue contains all 59 bundled photo records', () async {
    final engine = DailyScripturePhotographyEngine(
      preferences: await SharedPreferences.getInstance(),
    );
    await engine.initialize();
    expect(engine.photos, hasLength(59));
    expect(engine.photos.map((photo) => photo.id).toSet(), hasLength(59));
    for (final photo in engine.photos) {
      expect(photo.asset, startsWith('assets/images/journey_slideshow/'));
      expect(photo.textZones, isNotEmpty);
      expect(photo.negativeSpace, isNotEmpty);
      expect(photo.focalX, inInclusiveRange(0, 1));
      expect(photo.focalY, inInclusiveRange(0, 1));
      expect(photo.visualDensity, isNotEmpty);
      expect(photo.colorTemperature, isNotEmpty);
    }
  });

  test('catalogue contains the original 20 plus all 39 supplied images', () async {
    final engine = DailyScripturePhotographyEngine(
      preferences: await SharedPreferences.getInstance(),
    );
    await engine.initialize();
    final original = engine.photos.where((photo) =>
        photo.asset.contains('pexels-caleboquendo-') ||
        photo.asset.contains('pexels-chris-liu-') ||
        photo.asset.contains('pexels-ivan-s-') ||
        photo.asset.contains('pexels-jibarofoto-') ||
        photo.asset.contains('pexels-juliano-couto-') ||
        photo.asset.contains('pexels-leonardmandala-') ||
        photo.asset.contains('pexels-olivia-') ||
        photo.asset.contains('pexels-orbabz-') ||
        photo.asset.contains('pexels-rodolfoclix-') ||
        photo.asset.contains('pexels-savya-kapudasi-') ||
        photo.asset.contains('pexels-tara-winstead-') ||
        photo.asset.contains('pexels-tima-miroshnichenko-') ||
        photo.asset.contains('pexels-vladimirsrajber-') ||
        photo.asset.contains('pexels-yfnphilip-')).length;
    expect(original, 20);
    expect(engine.photos.length - original, 39);
  });

  test('selection favours requested orientation and text-safe region', () async {
    final engine = DailyScripturePhotographyEngine(
      preferences: await SharedPreferences.getInstance(),
      photos: photos,
    );
    await engine.initialize();
    final selected = await engine.photoFor(
      day: '2026-12-28',
      verseId: 'psalm-23-1',
      preferredOrientation: 'portrait',
      preferredTextZone: ScriptureTextZone.upperCentre,
    );
    expect(selected.id, 'portrait-top');
  });

  test('same day and verse retain the exact photo across engine restarts', () async {
    final preferences = await SharedPreferences.getInstance();
    final first = DailyScripturePhotographyEngine(
      preferences: preferences,
      photos: photos,
    );
    await first.initialize();
    final assigned = await first.photoFor(
      day: '2026-12-28',
      verseId: 'psalm-23-1',
      preferredOrientation: 'portrait',
    );

    final restarted = DailyScripturePhotographyEngine(
      preferences: preferences,
      photos: photos,
    );
    await restarted.initialize();
    final restored = await restarted.photoFor(
      day: '2026-12-28',
      verseId: 'psalm-23-1',
      preferredOrientation: 'landscape',
    );
    expect(restored.id, assigned.id);
  });

  test('a different verse/day receives a separate assignment', () async {
    final engine = DailyScripturePhotographyEngine(
      preferences: await SharedPreferences.getInstance(),
      photos: photos,
    );
    await engine.initialize();
    final a = await engine.photoFor(day: '2026-12-28', verseId: 'v1');
    final b = await engine.photoFor(day: '2026-12-29', verseId: 'v2');
    expect(engine.assignments, hasLength(2));
    expect(a.id, isNotEmpty);
    expect(b.id, isNotEmpty);
  });
}
