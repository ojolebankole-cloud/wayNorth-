import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waynorth_home_experience/daily_scripture/daily_scripture_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('weekly collection contains seven consecutive Sunday-to-Saturday days',
      () async {
    final engine = DailyScriptureEngine();
    await engine.initialize();
    final week = engine.current!;
    expect(week.entries, hasLength(7));
    expect(week.entries.first.day, week.weekStart);
    expect(week.entries.last.day, isNot(week.entries.first.day));
    expect(week.entries.map((entry) => entry.verse.id).toSet(), hasLength(7));
  });

  test('future days are unavailable and available days can be marked viewed',
      () async {
    final engine = DailyScriptureEngine();
    await engine.initialize();
    final week = engine.current!;
    final today = DateTime.now();
    final todayKey =
        '${today.year.toString().padLeft(4, '0')}-'
        '${today.month.toString().padLeft(2, '0')}-'
        '${today.day.toString().padLeft(2, '0')}';
    final future = week.entries.where((entry) => entry.day.compareTo(todayKey) > 0);
    for (final entry in future) {
      expect(engine.entryForDay(entry.day), isNull);
    }
    await engine.markViewed(todayKey);
    expect(engine.entryForDay(todayKey)!.viewed, isTrue);
  });

  test('daily assignments survive engine reinitialization', () async {
    final first = DailyScriptureEngine();
    await first.initialize();
    final original = first.current!.entries.map((entry) => entry.verse.id).toList();

    final second = DailyScriptureEngine();
    await second.initialize();
    final restored = second.current!.entries.map((entry) => entry.verse.id).toList();
    expect(restored, original);
  });


  test('viewed state persists and weekly availability reflects reached days', () async {
    final preferences = await SharedPreferences.getInstance();
    final first = DailyScriptureEngine(preferences: preferences);
    await first.initialize();
    final week = first.current!;
    final now = DateTime.now();
    final todayKey =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final expectedReached = (now.weekday % 7) + 1;
    expect(week.availableCount, expectedReached);
    await first.markViewed(todayKey);

    final restarted = DailyScriptureEngine(preferences: preferences);
    await restarted.initialize();
    expect(restarted.current!.entries
        .firstWhere((entry) => entry.day == todayKey).viewed, isTrue);
    expect(restarted.current!.availableCount, expectedReached);
  });

  test('catalogue has unique verse IDs and varied themes', () async {
    final engine = DailyScriptureEngine();
    await engine.initialize();
    expect(engine.catalog.length, greaterThanOrEqualTo(20));
    expect(engine.catalog.map((verse) => verse.id).toSet(),
        hasLength(engine.catalog.length));
    expect(engine.catalog.map((verse) => verse.theme).toSet().length,
        greaterThanOrEqualTo(8));
  });
}
