import 'prayer_time.dart';

class DailyPrayerTimes {
  final DateTime date; // calendar day at the place
  final List<PrayerTime> times; // ordered chronologically
  DailyPrayerTimes({required this.date, required this.times});

  PrayerTime? nextAfter(DateTime now) {
    for (final t in times) {
      if (t.time.isAfter(now)) return t;
    }
    return null; // none left (day finished)
  }

  PrayerTime? byName(String name) {
    for (final t in times) {
      if (t.name == name) return t;
    }
    return null;
  }
}
