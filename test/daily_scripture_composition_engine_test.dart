import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waynorth_home_experience/daily_scripture/daily_scripture_composition_engine.dart';
import 'package:waynorth_home_experience/daily_scripture/daily_scripture_photography_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ScripturePhoto photo() => const ScripturePhoto(
        id: 'test-photo', asset: 'assets/images/test.webp', width: 1200,
        height: 1800, orientation: 'portrait', brightness: 'dark',
        palette: ['#17243B'], subjects: ['landscape'],
        subjectPosition: 'right', negativeSpace: ['upper-left', 'left'],
        textZones: ['upper-left', 'left'],
        contrastTreatment: 'light-text-with-soft-dark-scrim',
        mood: ['peaceful'], visualDensity: 'low', colorTemperature: 'cool',
        focalX: .78, focalY: .52,
      );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('library contains all 16 distinct composition families', () {
    expect(ScriptureCompositionLibrary.all, hasLength(16));
    expect(ScriptureCompositionLibrary.all.map((c) => c.id).toSet(), hasLength(16));
    expect(ScriptureCompositionLibrary.all.map((c) => c.family).toSet(), hasLength(16));
    expect(ScriptureCompositionLibrary.all.every((c) => c.maxFontSize > c.minFontSize), isTrue);
  });

  test('composition adapts typography and line breaks to long Scripture', () async {
    final engine = DailyScriptureCompositionEngine();
    await engine.initialize();
    const verse = 'Trust in the LORD with all thine heart; and lean not unto thine own understanding. In all thy ways acknowledge him, and he shall direct thy paths.';
    final plan = await engine.compose(ScriptureCompositionRequest(
      day: '2026-12-28', verseId: 'prov-3-5-6', text: verse,
      photo: photo(), availableWidth: 360, availableHeight: 740,
    ));
    expect(plan.fontSize, greaterThan(0));
    expect(plan.lineBreaks, isNotEmpty);
    final laidOut = plan.applyLineBreaks(verse).replaceAll(RegExp(r'\s+'), ' ').trim();
    expect(laidOut, verse.replaceAll(RegExp(r'\s+'), ' ').trim());
  });

  test('same day and verse retain the assigned composition after restart', () async {
    final first = DailyScriptureCompositionEngine();
    await first.initialize();
    const request = ScriptureCompositionRequest(
      day: '2026-12-28', verseId: 'stable-verse', text: 'Be still, and know that I am God.', photo: ScripturePhoto(
        id: 'still', asset: 'still.webp', width: 1000, height: 1500,
        orientation: 'portrait', brightness: 'bright', palette: ['#DDD'],
        subjects: ['lake'], subjectPosition: 'lower', negativeSpace: ['upper-centre'],
        textZones: ['upper-centre'], contrastTreatment: 'dark-text', mood: ['peaceful'],
      ),
    );
    final original = await first.compose(request);
    final restarted = DailyScriptureCompositionEngine();
    await restarted.initialize();
    final restored = await restarted.compose(request);
    expect(restored.composition.id, original.composition.id);
  });

  test('reduced motion removes motion instruction from the plan', () async {
    final engine = DailyScriptureCompositionEngine();
    await engine.initialize();
    final plan = await engine.compose(ScriptureCompositionRequest(
      day: '2026-12-29', verseId: 'reduced-motion', text: 'The Lord is my shepherd; I shall not want.',
      photo: photo(), reducedMotion: true,
    ));
    expect(plan.motion, 'none');
  });
}
