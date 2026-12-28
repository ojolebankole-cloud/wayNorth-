import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

/// Editorial-safe regions in normalized image space. These are descriptive
/// placement hints, not hard pixel masks; the composition engine may refine them.
enum ScriptureTextZone {
  upperLeft('upper-left'),
  upperCentre('upper-centre'),
  upperRight('upper-right'),
  left('left'),
  right('right'),
  lowerCentre('lower-centre');

  const ScriptureTextZone(this.key);
  final String key;
}

class ScripturePhoto {
  const ScripturePhoto({
    required this.id,
    required this.asset,
    required this.width,
    required this.height,
    required this.orientation,
    required this.brightness,
    required this.palette,
    required this.subjects,
    required this.subjectPosition,
    required this.negativeSpace,
    required this.textZones,
    required this.contrastTreatment,
    required this.mood,
    this.visualDensity = 'medium',
    this.colorTemperature = 'neutral',
    this.focalX = 0.5,
    this.focalY = 0.5,
  });

  final String id;
  final String asset;
  final int width;
  final int height;
  final String orientation;
  final String brightness;
  final List<String> palette;
  final List<String> subjects;
  final String subjectPosition;
  final List<String> negativeSpace;
  final List<String> textZones;
  final String contrastTreatment;
  final List<String> mood;
  /// Editorial estimate of how visually busy the photograph is.
  final String visualDensity;
  /// Broad palette temperature used as a soft art-direction signal.
  final String colorTemperature;
  /// Normalized focal point (0–1), used to guide future crop-aware layouts.
  final double focalX;
  final double focalY;

  factory ScripturePhoto.fromJson(Map<String, dynamic> json) => ScripturePhoto(
        id: json['id'] as String,
        asset: json['asset'] as String,
        width: json['width'] as int,
        height: json['height'] as int,
        orientation: json['orientation'] as String,
        brightness: json['brightness'] as String,
        palette: List<String>.from(json['palette'] as List),
        subjects: List<String>.from(json['subjects'] as List),
        subjectPosition: json['subjectPosition'] as String,
        negativeSpace: List<String>.from(json['negativeSpace'] as List),
        textZones: List<String>.from(json['textZones'] as List),
        contrastTreatment: json['contrastTreatment'] as String,
        mood: List<String>.from(json['mood'] as List),
        visualDensity: json['visualDensity'] as String? ?? 'medium',
        colorTemperature: json['colorTemperature'] as String? ?? 'neutral',
        focalX: (json['focalPoint'] is Map
                ? (json['focalPoint']['x'] as num?)?.toDouble()
                : null) ??
            0.5,
        focalY: (json['focalPoint'] is Map
                ? (json['focalPoint']['y'] as num?)?.toDouble()
                : null) ??
            0.5,
      );
}

class ScripturePhotoAssignment {
  const ScripturePhotoAssignment({
    required this.day,
    required this.verseId,
    required this.photoId,
  });

  final String day;
  final String verseId;
  final String photoId;

  factory ScripturePhotoAssignment.fromJson(Map<String, dynamic> json) =>
      ScripturePhotoAssignment(
        day: json['day'] as String,
        verseId: json['verseId'] as String,
        photoId: json['photoId'] as String,
      );

  Map<String, dynamic> toJson() => {
        'day': day,
        'verseId': verseId,
        'photoId': photoId,
      };
}

/// Selects and persists one photograph for each daily verse. The same day and
/// verse always resolve to the same photograph after restart. The selector
/// balances aspect ratio, available type-safe space, contrast and recent use.
class DailyScripturePhotographyEngine {
  DailyScripturePhotographyEngine({
    SharedPreferences? preferences,
    List<ScripturePhoto>? photos,
  })  : _preferences = preferences,
        _injectedPhotos = photos;

  static const String _assetPath =
      'assets/data/daily_scripture_photography.json';
  static const String _storageKey = 'waynorth.daily_scripture.photos.v1';

  SharedPreferences? _preferences;
  final List<ScripturePhoto>? _injectedPhotos;
  List<ScripturePhoto> _photos = [];
  final Map<String, ScripturePhotoAssignment> _assignments = {};

  List<ScripturePhoto> get photos => List.unmodifiable(_photos);
  List<ScripturePhotoAssignment> get assignments =>
      List.unmodifiable(_assignments.values);

  Future<void> initialize() async {
    _preferences ??= await SharedPreferences.getInstance();
    if (_injectedPhotos != null) {
      _photos = List.unmodifiable(_injectedPhotos);
    } else {
      final decoded = jsonDecode(await rootBundle.loadString(_assetPath))
          as Map<String, dynamic>;
      _photos = (decoded['photos'] as List)
          .map((item) => ScripturePhoto.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList(growable: false);
    }
    _validateCatalog();
    final raw = _preferences!.getString(_storageKey);
    if (raw != null) {
      try {
        final records = (jsonDecode(raw) as List)
            .map((item) => ScripturePhotoAssignment.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ));
        for (final record in records) {
          if (_photos.any((photo) => photo.id == record.photoId)) {
            _assignments[_key(record.day, record.verseId)] = record;
          }
        }
      } catch (_) {
        _assignments.clear();
      }
    }
  }

  /// [preferredOrientation] accepts `portrait`, `landscape`, or `any`.
  /// [textLength] is the exact verse character count, used only to favour
  /// larger negative-space regions for longer passages.
  Future<ScripturePhoto> photoFor({
    required String day,
    required String verseId,
    String preferredOrientation = 'any',
    int textLength = 120,
    ScriptureTextZone preferredTextZone = ScriptureTextZone.upperCentre,
    Set<String> preferredMoods = const {},
  }) async {
    if (_photos.isEmpty) await initialize();
    final key = _key(day, verseId);
    final existing = _assignments[key];
    if (existing != null) return _photoById(existing.photoId);

    final recentIds = _recentPhotoIds(day);
    final scored = _photos.map((photo) => _ScoredPhoto(
          photo,
          _score(
            photo,
            orientation: preferredOrientation,
            textLength: textLength,
            zone: preferredTextZone.key,
            moods: preferredMoods,
            avoidRecent: recentIds,
          ),
        )).toList()
      ..sort((a, b) => b.score.compareTo(a.score));

    // Deterministic tie-breaking prevents restart-time drift even before the
    // assignment is persisted. A small top-tier pool keeps the rotation varied.
    final best = scored.first.score;
    final finalists = scored.where((item) => item.score >= best - 1.25).toList();
    finalists.sort((a, b) => _stableRank('$key:${a.photo.id}')
        .compareTo(_stableRank('$key:${b.photo.id}')));
    final selected = finalists.first.photo;
    final assignment = ScripturePhotoAssignment(
      day: day,
      verseId: verseId,
      photoId: selected.id,
    );
    _assignments[key] = assignment;
    await _persist();
    return selected;
  }

  ScripturePhoto photoById(String id) => _photoById(id);

  double _score(
    ScripturePhoto photo, {
    required String orientation,
    required int textLength,
    required String zone,
    required Set<String> moods,
    required Set<String> avoidRecent,
  }) {
    var score = 0.0;
    if (orientation == 'any' || orientation == photo.orientation) score += 2.0;
    if (photo.textZones.contains(zone)) score += 3.0;
    if (photo.negativeSpace.contains(zone)) score += 1.5;
    if (textLength > 180 && photo.negativeSpace.length >= 3) score += 1.0;
    if (textLength > 180 && photo.visualDensity == 'high') score -= 0.8;
    if (textLength < 75 && photo.textZones.length >= 2) score += 0.35;
    if (moods.any(photo.mood.contains)) score += 1.0;
    // Editorially quiet photographs are safer for long passages; warm/cool
    // palette tags remain soft signals rather than hard theme restrictions.
    if (textLength > 140 && photo.visualDensity.startsWith('low')) score += 0.35;
    if (photo.focalX < 0.18 || photo.focalX > 0.82) {
      if (zone.contains('left') && photo.focalX > 0.82) score += 0.2;
      if (zone.contains('right') && photo.focalX < 0.18) score += 0.2;
    }
    if (avoidRecent.contains(photo.id)) score -= 4.0;
    return score;
  }

  Set<String> _recentPhotoIds(String day) {
    final parsed = DateTime.tryParse(day);
    if (parsed == null) return {};
    final cutoff = parsed.subtract(const Duration(days: 6));
    return _assignments.values.where((assignment) {
      final date = DateTime.tryParse(assignment.day);
      return date != null && !date.isBefore(cutoff) && date.isBefore(parsed);
    }).map((assignment) => assignment.photoId).toSet();
  }

  ScripturePhoto _photoById(String id) =>
      _photos.firstWhere((photo) => photo.id == id);

  void _validateCatalog() {
    if (_photos.isEmpty) throw StateError('Photography catalogue is empty.');
    final ids = _photos.map((photo) => photo.id).toSet();
    if (ids.length != _photos.length) {
      throw StateError('Photography catalogue contains duplicate IDs.');
    }
    for (final photo in _photos) {
      if (photo.width <= 0 || photo.height <= 0 || photo.asset.isEmpty) {
        throw StateError('Invalid photography metadata for ${photo.id}.');
      }
      if (photo.orientation != 'portrait' &&
          photo.orientation != 'landscape') {
        throw StateError('Invalid orientation for ${photo.id}.');
      }
      if (photo.focalX < 0 || photo.focalX > 1 ||
          photo.focalY < 0 || photo.focalY > 1) {
        throw StateError('Invalid focal point for ${photo.id}.');
      }
      if (photo.textZones.isEmpty || photo.negativeSpace.isEmpty) {
        throw StateError('Missing editorial safe-zone metadata for ${photo.id}.');
      }
    }
  }

  Future<void> _persist() async {
    await _preferences!.setString(
      _storageKey,
      jsonEncode(_assignments.values.map((item) => item.toJson()).toList()),
    );
  }

  String _key(String day, String verseId) => '$day::$verseId';

  int _stableRank(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }
}

class _ScoredPhoto {
  const _ScoredPhoto(this.photo, this.score);
  final ScripturePhoto photo;
  final double score;
}
