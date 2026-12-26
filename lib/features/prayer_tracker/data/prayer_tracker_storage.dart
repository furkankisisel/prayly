import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Dört durum: kılmadı (none), kaza, kıldı (kilindi), cemaatle.
enum PrayerStatus { none, kaza, kilindi, cemaat }

extension PrayerStatusX on PrayerStatus {
  String get code => switch (this) {
    PrayerStatus.none => 'none',
    PrayerStatus.kaza => 'kaza',
    PrayerStatus.kilindi => 'kilindi',
    PrayerStatus.cemaat => 'cemaat',
  };
  static PrayerStatus from(String raw) {
    switch (raw) {
      case 'kaza':
        return PrayerStatus.kaza;
      case 'kilindi':
        return PrayerStatus.kilindi;
      case 'cemaat':
        return PrayerStatus.cemaat;
      case 'none':
      default:
        return PrayerStatus.none;
    }
  }
}

/// Namaz kılınan cami. Koordinatlar yalnızca haritadan seçilen camilerde var.
class PrayerLocation {
  final String name;
  final String? imagePath;
  final DateTime firstVisited;
  final double? lat;
  final double? lon;

  const PrayerLocation({
    required this.name,
    this.imagePath,
    required this.firstVisited,
    this.lat,
    this.lon,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'imagePath': imagePath,
    'firstVisited': firstVisited.toIso8601String(),
    if (lat != null) 'lat': lat,
    if (lon != null) 'lon': lon,
  };

  factory PrayerLocation.fromJson(Map<String, dynamic> json) => PrayerLocation(
    name: json['name'] as String,
    imagePath: json['imagePath'] as String?,
    firstVisited: DateTime.parse(json['firstVisited'] as String),
    lat: ((json['lat'] ?? json['latitude']) as num?)?.toDouble(),
    lon: ((json['lon'] ?? json['longitude']) as num?)?.toDouble(),
  );

  /// Chains of mosques share names ("Merkez Camii"), so mapped ones are told
  /// apart by a ~100 m grid cell.
  String get uniqueId => lat == null || lon == null
      ? name
      : '$name@${lat!.toStringAsFixed(3)},${lon!.toStringAsFixed(3)}';
}

/// Namaz takip detayı
class PrayerRecord {
  final PrayerStatus status;
  final PrayerLocation? location; // null means not in mosque
  final DateTime? recordedAt;
  final bool isNewLocation;

  const PrayerRecord({
    required this.status,
    this.location,
    this.recordedAt,
    this.isNewLocation = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status.code,
      'location': location?.toJson(),
      'recordedAt': recordedAt?.toIso8601String(),
      'isNewLocation': isNewLocation,
    };
  }

  factory PrayerRecord.fromJson(Map<String, dynamic> json) {
    return PrayerRecord(
      status: PrayerStatusX.from(json['status'] as String),
      location: json['location'] != null
          ? PrayerLocation.fromJson(json['location'] as Map<String, dynamic>)
          : null,
      recordedAt: json['recordedAt'] != null
          ? DateTime.parse(json['recordedAt'] as String)
          : null,
      isNewLocation: json['isNewLocation'] as bool? ?? false,
    );
  }
}

typedef DayRecords = Map<String, PrayerRecord>;

class PrayerTrackerStorage {
  static const _keyV2 = 'prayer_tracker_day_v2'; // status map
  static const _keyV3 = 'prayer_tracker_day_v3'; // PrayerRecord map
  static const _keyLocations = 'prayer_locations'; // PrayerLocation list
  static const _keyExcused = 'prayer_excused_days_v1';
  static const _keyQadaOwed = 'prayer_qada_owed_v1';
  static const _keyQadaDone = 'prayer_qada_done_v1';

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  static DateTime? _parseDay(String raw) {
    final p = raw.split('-').map(int.tryParse).toList();
    if (p.length != 3 || p.contains(null)) return null;
    return DateTime(p[0]!, p[1]!, p[2]!);
  }

  /// Drops the in-memory copy, since widgets write to the same store.
  Future<void> refresh() async =>
      (await SharedPreferences.getInstance()).reload();

  /// The whole log in one pass, keyed by local midnight.
  Future<Map<DateTime, DayRecords>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final out = <DateTime, DayRecords>{};
    // v2 first so that newer v3 entries win for the same day.
    final keys = prefs.getKeys().toList()..sort();
    for (final k in keys) {
      final v3 = k.startsWith('$_keyV3-');
      if (!v3 && !k.startsWith('$_keyV2-')) continue;
      final day = _parseDay(k.substring(_keyV3.length + 1));
      final raw = prefs.getString(k);
      if (day == null || raw == null) continue;
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        out[day] = {
          for (final e in map.entries)
            e.key: v3
                ? PrayerRecord.fromJson(e.value as Map<String, dynamic>)
                : PrayerRecord(status: PrayerStatusX.from(e.value as String)),
        };
      } catch (_) {
        // One corrupt day must not hide the rest of the history.
      }
    }
    return out;
  }

  Future<void> saveDay(DateTime date, DayRecords records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      '$_keyV3-${_dayKey(date)}',
      jsonEncode(records.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  Future<Set<DateTime>> loadExcused() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final s in prefs.getStringList(_keyExcused) ?? const <String>[])
        ?_parseDay(s),
    };
  }

  Future<void> saveExcused(Set<DateTime> days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyExcused, days.map(_dayKey).toList());
  }

  Future<Map<String, int>> _loadCounts(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).cast<String, int>();
  }

  Future<(Map<String, int> owed, Map<String, int> done)> loadQada() async =>
      (await _loadCounts(_keyQadaOwed), await _loadCounts(_keyQadaDone));

  Future<void> saveQada(Map<String, int> owed, Map<String, int> done) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyQadaOwed, jsonEncode(owed));
    await prefs.setString(_keyQadaDone, jsonEncode(done));
  }

  Future<List<PrayerLocation>> loadSavedLocations() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLocations);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          PrayerLocation.fromJson(e as Map<String, dynamic>),
      ];
    } catch (_) {
      return [];
    }
  }

  /// Returns true when the mosque was not known before.
  Future<bool> saveLocation(PrayerLocation location) async {
    final locations = await loadSavedLocations();
    if (locations.any((l) => l.uniqueId == location.uniqueId)) return false;
    locations.add(location);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyLocations,
      jsonEncode(locations.map((l) => l.toJson()).toList()),
    );
    return true;
  }
}
