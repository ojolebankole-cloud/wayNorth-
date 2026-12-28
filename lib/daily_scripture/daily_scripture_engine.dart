import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

/// A verified, bundled Scripture selection used by Daily Scripture Editions.
class DailyScriptureVerse {
  const DailyScriptureVerse({
    required this.id,
    required this.reference,
    required this.text,
    required this.theme,
    required this.translation,
  });

  final String id;
  final String reference;
  final String text;
  final String theme;
  final String translation;

  factory DailyScriptureVerse.fromJson(Map<String, dynamic> json) =>
      DailyScriptureVerse(
        id: json['id'] as String,
        reference: json['reference'] as String,
        text: json['text'] as String,
        theme: json['theme'] as String,
        translation: json['translation'] as String? ?? 'KJV',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'text': text,
        'theme': theme,
        'translation': translation,
      };
}

class DailyScriptureEntry {
  const DailyScriptureEntry({
    required this.day,
    required this.verse,
    required this.viewed,
  });

  /// Local calendar date in YYYY-MM-DD form.
  final String day;
  final DailyScriptureVerse verse;
  final bool viewed;

  bool get isAvailable => day.compareTo(_dateKey(DateTime.now())) <= 0;

  DailyScriptureEntry copyWith({bool? viewed}) => DailyScriptureEntry(
        day: day,
        verse: verse,
        viewed: viewed ?? this.viewed,
      );

  Map<String, dynamic> toJson() => {
        'day': day,
        'verse': verse.toJson(),
        'viewed': viewed,
      };

  factory DailyScriptureEntry.fromJson(Map<String, dynamic> json) =>
      DailyScriptureEntry(
        day: json['day'] as String,
        verse: DailyScriptureVerse.fromJson(
          Map<String, dynamic>.from(json['verse'] as Map),
        ),
        viewed: json['viewed'] as bool? ?? false,
      );
}

class WeeklyScriptureCollection {
  const WeeklyScriptureCollection({
    required this.weekStart,
    required this.entries,
  });

  /// Sunday local date in YYYY-MM-DD form.
  final String weekStart;
  final List<DailyScriptureEntry> entries;

  int get availableCount => entries.where((entry) => entry.isAvailable).length;
  int get viewedCount => entries.where((entry) => entry.viewed).length;
  int get currentIndex {
    final today = _dateKey(DateTime.now());
    final index = entries.indexWhere((entry) => entry.day == today);
    if (index >= 0) return index;
    return (availableCount - 1).clamp(0, 6).toInt();
  }

  DailyScriptureEntry? get today =>
      entries.where((entry) => entry.day == _dateKey(DateTime.now())).firstOrNull;

  Map<String, dynamic> toJson() => {
        'weekStart': weekStart,
        'entries': entries.map((entry) => entry.toJson()).toList(),
      };

  factory WeeklyScriptureCollection.fromJson(Map<String, dynamic> json) =>
      WeeklyScriptureCollection(
        weekStart: json['weekStart'] as String,
        entries: (json['entries'] as List)
            .map((entry) => DailyScriptureEntry.fromJson(
                  Map<String, dynamic>.from(entry as Map),
                ))
            .toList(),
      );
}

/// Hybrid random selector: random choice with thematic variety and recent-use
/// avoidance. Assignments are generated once per week and persisted.
class DailyScriptureEngine {
  DailyScriptureEngine({
    SharedPreferences? preferences,
    Random? random,
  })  : _preferences = preferences,
        _random = random ?? Random();

  static const String _collectionKey = 'waynorth.daily_scripture.current.v1';
  static const String _archiveKey = 'waynorth.daily_scripture.archive.v1';
  static const String _catalogAsset = 'assets/data/daily_scripture_kjv.json';

  SharedPreferences? _preferences;
  final Random _random;
  List<DailyScriptureVerse>? _catalog;
  WeeklyScriptureCollection? _current;
  List<WeeklyScriptureCollection> _archive = [];

  WeeklyScriptureCollection? get current => _current;
  List<WeeklyScriptureCollection> get archive =>
      List.unmodifiable(_archive.reversed);
  List<DailyScriptureVerse> get catalog =>
      List.unmodifiable(_catalog ?? const []);

  Future<void> initialize() async {
    _preferences ??= await SharedPreferences.getInstance();
    await _loadCatalog();
    await _loadArchive();
    final today = DateTime.now();
    final start = _dateKey(_sundayOf(today));
    final saved = _preferences!.getString(_collectionKey);
    if (saved != null) {
      try {
        final parsed = WeeklyScriptureCollection.fromJson(
          Map<String, dynamic>.from(jsonDecode(saved) as Map),
        );
        if (parsed.weekStart == start && parsed.entries.length == 7) {
          _current = parsed;
          return;
        }
        _archive.removeWhere((week) => week.weekStart == parsed.weekStart);
        _archive.add(parsed);
        await _saveArchive();
      } catch (_) {
        // A malformed local cache is discarded and safely regenerated.
      }
    }
    _current = _generateWeek(_sundayOf(today));
    await _persistCurrent();
  }

  Future<void> markViewed(String dayKey) async {
    final week = _requireCurrent();
    final index = week.entries.indexWhere((entry) => entry.day == dayKey);
    if (index < 0 || !week.entries[index].isAvailable) return;
    final updated = [...week.entries];
    updated[index] = updated[index].copyWith(viewed: true);
    _current = WeeklyScriptureCollection(
      weekStart: week.weekStart,
      entries: updated,
    );
    await _persistCurrent();
  }

  /// Returns null for future days. Previous/current days are available.
  DailyScriptureEntry? entryForDay(String dayKey) {
    final week = _current;
    if (week == null) return null;
    for (final entry in week.entries) {
      if (entry.day == dayKey && entry.isAvailable) return entry;
    }
    return null;
  }

  Future<void> _loadCatalog() async {
    final raw = await rootBundle.loadString(_catalogAsset);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final verses = (decoded['verses'] as List)
        .map((item) => DailyScriptureVerse.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
    if (verses.length < 7) {
      throw StateError('Daily Scripture catalogue must contain at least 7 verses.');
    }
    final ids = verses.map((verse) => verse.id).toSet();
    if (ids.length != verses.length) {
      throw StateError('Daily Scripture catalogue contains duplicate IDs.');
    }
    _catalog = verses;
  }

  Future<void> _loadArchive() async {
    final raw = _preferences!.getString(_archiveKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw) as List;
      _archive = decoded
          .map((item) => WeeklyScriptureCollection.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList();
    } catch (_) {
      _archive = [];
    }
  }

  WeeklyScriptureCollection _generateWeek(DateTime sunday) {
    final usedReferences = <String>{
      for (final week in _archive)
        for (final entry in week.entries) entry.verse.reference,
    };
    final available = [...(_catalog ?? const <DailyScriptureVerse>[])]
      ..shuffle(_random);
    final fresh = available
        .where((verse) => !usedReferences.contains(verse.reference))
        .toList();
    final pool = fresh.length >= 7 ? fresh : available;
    final selected = <DailyScriptureVerse>[];
    final usedIds = <String>{};
    String? previousTheme;
    for (var day = 0; day < 7; day++) {
      final candidates = pool
          .where((verse) =>
              !usedIds.contains(verse.id) && verse.theme != previousTheme)
          .toList();
      final fallback = pool
          .where((verse) => !usedIds.contains(verse.id))
          .toList();
      final choices = candidates.isNotEmpty ? candidates : fallback;
      final choice = choices[_random.nextInt(choices.length)];
      selected.add(choice);
      usedIds.add(choice.id);
      previousTheme = choice.theme;
    }
    final entries = List.generate(
      7,
      (index) => DailyScriptureEntry(
        day: _dateKey(sunday.add(Duration(days: index))),
        verse: selected[index],
        viewed: false,
      ),
    );
    return WeeklyScriptureCollection(
      weekStart: _dateKey(sunday),
      entries: entries,
    );
  }

  Future<void> _persistCurrent() async {
    await _preferences!.setString(
      _collectionKey,
      jsonEncode(_requireCurrent().toJson()),
    );
    await _saveArchive();
  }

  Future<void> _saveArchive() async {
    // Keep a rolling year of completed weeks, newest last.
    if (_archive.length > 52) {
      _archive = _archive.sublist(_archive.length - 52);
    }
    await _preferences!.setString(
      _archiveKey,
      jsonEncode(_archive.map((week) => week.toJson()).toList()),
    );
  }

  WeeklyScriptureCollection _requireCurrent() =>
      _current ?? (throw StateError('Initialize DailyScriptureEngine first.'));
}

DateTime _sundayOf(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return local.subtract(Duration(days: local.weekday % 7));
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
