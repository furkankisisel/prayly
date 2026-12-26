import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'entities/daily_prayer_times.dart';
import 'entities/prayer_place.dart';
import 'entities/prayer_time.dart';

/// Calculation authorities. Ids match the Aladhan numbering that older
/// versions of the app persisted.
enum CalcMethod {
  diyanet(13, 'Diyanet İşleri Başkanlığı'),
  muslimWorldLeague(3, 'Muslim World League'),
  ummAlQura(4, 'Umm al-Qura, Makkah'),
  egyptian(5, 'Egyptian General Authority'),
  karachi(1, 'Karachi'),
  northAmerica(2, 'ISNA, North America'),
  kuwait(9, 'Kuwait'),
  qatar(10, 'Qatar'),
  singapore(11, 'Singapore');

  final int id;
  final String label;
  const CalcMethod(this.id, this.label);

  static CalcMethod fromId(int id) =>
      values.firstWhere((m) => m.id == id, orElse: () => diyanet);

  adhan.CalculationParameters get params => switch (this) {
    diyanet => adhan.CalculationMethodParameters.turkiye(),
    muslimWorldLeague => adhan.CalculationMethodParameters.muslimWorldLeague(),
    ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
    egyptian => adhan.CalculationMethodParameters.egyptian(),
    karachi => adhan.CalculationMethodParameters.karachi(),
    northAmerica => adhan.CalculationMethodParameters.northAmerica(),
    kuwait => adhan.CalculationMethodParameters.kuwait(),
    qatar => adhan.CalculationMethodParameters.qatar(),
    singapore => adhan.CalculationMethodParameters.singapore(),
  };
}

/// Computes prayer times on the device: no network, no cache to go stale.
class PrayerCalculator {
  const PrayerCalculator();

  static bool _tzReady = false;
  static void _ensureTz() {
    if (_tzReady) return;
    tzdata.initializeTimeZones();
    _tzReady = true;
  }

  static tz.Location? _zone(PrayerPlace place) {
    final name = place.timezone;
    if (name == null) return null;
    _ensureTz();
    return tz.timeZoneDatabase.locations[name];
  }

  /// Today's calendar date at [place].
  DateTime dateAt(PrayerPlace place, DateTime now) {
    final zone = _zone(place);
    final local = zone == null ? now : tz.TZDateTime.from(now, zone);
    return DateTime(local.year, local.month, local.day);
  }

  DailyPrayerTimes forDate(
    PrayerPlace place,
    DateTime date, {
    CalcMethod method = CalcMethod.diyanet,
  }) {
    final zone = _zone(place);
    final t = adhan.PrayerTimes(
      date: DateTime(date.year, date.month, date.day, 12),
      coordinates: adhan.Coordinates(place.lat, place.lon),
      calculationParameters: method.params,
    );

    PrayerTime make(String name, DateTime utc) {
      final wall = zone == null ? utc.toLocal() : tz.TZDateTime.from(utc, zone);
      return PrayerTime(
        name,
        utc.toLocal(),
        clock:
            '${wall.hour.toString().padLeft(2, '0')}:${wall.minute.toString().padLeft(2, '0')}',
      );
    }

    // Turkish practice: the morning congregation starts about an hour before
    // sunrise, but never before dawn itself.
    final oneHourBefore = t.sunrise.subtract(const Duration(hours: 1));
    final sabah = oneHourBefore.isAfter(t.fajr) ? oneHourBefore : t.fajr;

    return DailyPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      times: [
        make(PrayerNames.imsak, t.fajr),
        make(PrayerNames.sabah, sabah),
        make(PrayerNames.gunes, t.sunrise),
        make(PrayerNames.ogle, t.dhuhr),
        make(PrayerNames.ikindi, t.asr),
        make(PrayerNames.aksam, t.maghrib),
        make(PrayerNames.yatsi, t.isha),
      ],
    );
  }

  /// [count] consecutive days starting at [start].
  List<DailyPrayerTimes> forDays(
    PrayerPlace place,
    DateTime start,
    int count, {
    CalcMethod method = CalcMethod.diyanet,
  }) => [
    for (var i = 0; i < count; i++)
      forDate(
        place,
        DateTime(start.year, start.month, start.day + i),
        method: method,
      ),
  ];
}
