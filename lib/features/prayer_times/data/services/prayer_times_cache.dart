import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/prayer_place.dart';

class PrayerTimesCacheService {
  static const _placeKey = 'prayer_place_v2';
  static const _methodKey = 'prayer_calc_method';
  static const _legacyCityKey = 'prayer_last_city';
  static const _notifOnTimeKey = 'notif_on_time_enabled';
  static const _notifPreKey = 'notif_pre_enabled';
  static const _notifPreMinutesKey = 'notif_pre_minutes';
  static const _notifPerPrayerKey = 'notif_per_prayer_v1';
  static const _notifPausedKey = 'notif_paused_flag';
  static const _notifSoundKey = 'notif_sound_choice_v1';

  Future<void> saveMethod(int method) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_methodKey, method);
  }

  Future<int?> loadMethod() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_methodKey);
  }

  Future<void> savePlace(PrayerPlace place) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_placeKey, jsonEncode(place.toJson()));
  }

  Future<PrayerPlace?> loadPlace() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_placeKey);
    if (raw != null) {
      try {
        return PrayerPlace.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {}
    }
    // Installs older than the place model kept onboarding coordinates only.
    final lat = prefs.getDouble('onboarding_location_lat_v1');
    final lon = prefs.getDouble('onboarding_location_lng_v1');
    if (prefs.getString(_legacyCityKey) == null && lat != null && lon != null) {
      return PrayerPlace(lat: lat, lon: lon, isGps: true);
    }
    return null;
  }

  /// City saved by an older version, which had no coordinates attached.
  Future<String?> loadLegacyCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_legacyCityKey);
  }

  Future<void> saveNotificationSettings({
    required bool onTime,
    required bool pre,
    required int preMinutes,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifOnTimeKey, onTime);
    await prefs.setBool(_notifPreKey, pre);
    await prefs.setInt(_notifPreMinutesKey, preMinutes);
  }

  Future<(bool onTime, bool pre, int preMinutes)>
  loadNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final onTime = prefs.getBool(_notifOnTimeKey) ?? true;
    final pre = prefs.getBool(_notifPreKey) ?? false;
    final preMinutes = prefs.getInt(_notifPreMinutesKey) ?? 10;
    return (onTime, pre, preMinutes);
  }

  Future<void> savePaused(bool paused) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifPausedKey, paused);
  }

  Future<bool> loadPaused() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notifPausedKey) ?? false;
  }

  Future<void> savePerPrayerNotificationSettings(
    Map<String, Map<String, dynamic>> map,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notifPerPrayerKey, jsonEncode(map));
  }

  Future<Map<String, Map<String, dynamic>>>
  loadPerPrayerNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_notifPerPrayerKey);
    if (raw == null) return {};
    try {
      final decoded = (jsonDecode(raw) as Map).map(
        (k, v) => MapEntry(
          k.toString(),
          (v as Map).map((k2, v2) => MapEntry(k2.toString(), v2)),
        ),
      );
      return decoded;
    } catch (_) {
      return {};
    }
  }

  Future<void> saveSound(String soundId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_notifSoundKey, soundId);
  }

  Future<String?> loadSound() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_notifSoundKey);
  }
}
