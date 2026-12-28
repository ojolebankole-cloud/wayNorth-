import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waynorth_home_experience/daily_scripture/daily_scripture_photography_engine.dart';
import 'package:waynorth_home_experience/daily_scripture/daily_scripture_composition_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dashboard and status resolve the same persisted daily artwork identity', () async {
    SharedPreferences.setMockInitialValues({});
    const day = '2026-12-28';
    const verseId = 'sync-test-verse';
    const text = 'The Lord is my shepherd; I shall not want.';

    final dashboardPhotos = DailyScripturePhotographyEngine();
    final dashboardCompositions = DailyScriptureCompositionEngine();
    await Future.wait([
      dashboardPhotos.initialize(),
      dashboardCompositions.initialize(),
    ]);
    final dashboardPhoto = await dashboardPhotos.photoFor(
      day: day,
      verseId: verseId,
      preferredOrientation: 'portrait',
      textLength: text.length,
      preferredMoods: const {'peaceful', 'reflective'},
    );
    final dashboardPlan = await dashboardCompositions.compose(
      ScriptureCompositionRequest(
        day: day,
        verseId: verseId,
        text: text,
        photo: dashboardPhoto,
        availableWidth: 1200,
        availableHeight: 280,
      ),
    );

    // The immersive status creates independent engine instances, just as the
    // dashboard does. Shared persisted assignments must keep identity stable.
    final statusPhotos = DailyScripturePhotographyEngine();
    final statusCompositions = DailyScriptureCompositionEngine();
    await Future.wait([
      statusPhotos.initialize(),
      statusCompositions.initialize(),
    ]);
    final statusPhoto = await statusPhotos.photoFor(
      day: day,
      verseId: verseId,
      preferredOrientation: 'portrait',
      textLength: text.length,
      preferredMoods: const {'peaceful', 'reflective'},
    );
    final statusPlan = await statusCompositions.compose(
      ScriptureCompositionRequest(
        day: day,
        verseId: verseId,
        text: text,
        photo: statusPhoto,
        availableWidth: 900,
        availableHeight: 780,
      ),
    );

    expect(statusPhoto.id, dashboardPhoto.id);
    expect(statusPlan.composition.id, dashboardPlan.composition.id);
    expect(statusPlan.applyLineBreaks(text).replaceAll('\n', ' '),
        text.replaceAll(RegExp(r'\s+'), ' '));
  });
}
