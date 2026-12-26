import 'package:flutter/material.dart';

import '../../features/prayer_times/domain/entities/daily_prayer_times.dart';
import '../../features/prayer_times/domain/entities/prayer_time.dart';

/// The look of the sky during each prayer period.
enum SkyPhase {
  night(
    [Color(0xFF060A1E), Color(0xFF111A45), Color(0xFF2B2F66)],
    wall: Color(0xFF0C1230),
    shade: Color(0xFF070B20),
    dome: Color(0xFF19224D),
    darkSky: true,
  ),
  dawn(
    [Color(0xFF151A48), Color(0xFF4F4686), Color(0xFFE79A86)],
    wall: Color(0xFF231F4C),
    shade: Color(0xFF181538),
    dome: Color(0xFF37306B),
    darkSky: true,
  ),
  morning(
    [Color(0xFF7CC0EE), Color(0xFFA9D9F4), Color(0xFFFBE6BE)],
    wall: Color(0xFFF3E6CF),
    shade: Color(0xFFD9C4A3),
    dome: Color(0xFF5B8FB0),
  ),
  noon(
    [Color(0xFF6DB5EC), Color(0xFF97CFF4), Color(0xFFD6EEFB)],
    wall: Color(0xFFF7F1E6),
    shade: Color(0xFFD8D0C2),
    dome: Color(0xFF4A86AD),
  ),
  afternoon(
    [Color(0xFF7DB3DC), Color(0xFFE5C793), Color(0xFFF8DDA6)],
    wall: Color(0xFFEBD2A8),
    shade: Color(0xFFC6A274),
    dome: Color(0xFF6A7F94),
  ),
  sunset(
    [Color(0xFF221A4D), Color(0xFF8A3D6D), Color(0xFFF1823F)],
    wall: Color(0xFF2A1B43),
    shade: Color(0xFF1C1230),
    dome: Color(0xFF43285C),
    darkSky: true,
  );

  final List<Color> stops;
  final Color wall;
  final Color shade;
  final Color dome;
  final bool darkSky;
  const SkyPhase(
    this.stops, {
    required this.wall,
    required this.shade,
    required this.dome,
    this.darkSky = false,
  });

  Color get ink => darkSky ? Colors.white : const Color(0xFF0B1A38);

  static SkyPhase of(String currentPrayer) => switch (currentPrayer) {
    PrayerNames.imsak || PrayerNames.sabah => dawn,
    PrayerNames.gunes => morning,
    PrayerNames.ogle => noon,
    PrayerNames.ikindi => afternoon,
    PrayerNames.aksam => sunset,
    _ => night,
  };
}

/// Position of the sun (day) or moon (night) along its arc, 0 = rising.
({double t, bool moon}) celestialAt(DailyPrayerTimes day, DateTime now) {
  final rise = day.byName(PrayerNames.gunes)!.time;
  final set = day.byName(PrayerNames.aksam)!.time;
  double ratio(DateTime a, DateTime b) =>
      (now.difference(a).inSeconds / b.difference(a).inSeconds).clamp(0, 1);
  const day24 = Duration(days: 1);
  if (now.isBefore(rise)) {
    return (t: ratio(set.subtract(day24), rise), moon: true);
  }
  if (now.isBefore(set)) return (t: ratio(rise, set), moon: false);
  return (t: ratio(set, rise.add(day24)), moon: true);
}
