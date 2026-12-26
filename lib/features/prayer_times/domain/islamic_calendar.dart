import 'package:hijri/hijri_calendar.dart';

import 'entities/daily_prayer_times.dart';
import 'entities/prayer_time.dart';

enum HolyNight { mevlid, regaip, mirac, berat, kadir }

enum HolyPeriod { ramadan, eidFitr, eidAdha }

/// Hijri-calendar rules computed from the Umm al-Qura tables, so nothing needs
/// yearly hand-maintenance. Moon-sighting can shift official Diyanet dates by a
/// day.
abstract final class IslamicCalendar {
  static HijriCalendar hijri(DateTime d) =>
      HijriCalendar.fromDate(DateTime(d.year, d.month, d.day));

  static const monthsTr = [
    'Muharrem', 'Safer', 'Rebiülevvel', 'Rebiülahir', 'Cemaziyelevvel',
    'Cemaziyelahir', 'Recep', 'Şaban', 'Ramazan', 'Şevval', 'Zilkade',
    'Zilhicce', //
  ];
  static const monthsEn = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani', 'Jumada al-Ula',
    'Jumada al-Akhirah', 'Rajab', 'Shaban', 'Ramadan', 'Shawwal',
    'Dhu al-Qadah', 'Dhu al-Hijjah', //
  ];

  static String label(DateTime d, String languageCode) {
    final h = hijri(d);
    final months = languageCode == 'tr' ? monthsTr : monthsEn;
    return '${h.hDay} ${months[h.hMonth - 1]} ${h.hYear}';
  }

  static DateTime _nextDay(DateTime d) => DateTime(d.year, d.month, d.day + 1);

  /// The holy night observed on the *evening* of [d]. An Islamic day starts at
  /// sunset, so the evening of [d] belongs to the hijri date of the next day.
  static HolyNight? nightOf(DateTime d) {
    final h = hijri(_nextDay(d));
    if (h.hMonth == 3 && h.hDay == 12) return HolyNight.mevlid;
    if (h.hMonth == 7 && d.weekday == DateTime.thursday && h.hDay <= 7) {
      return HolyNight.regaip;
    }
    if (h.hMonth == 7 && h.hDay == 27) return HolyNight.mirac;
    if (h.hMonth == 8 && h.hDay == 15) return HolyNight.berat;
    if (h.hMonth == 9 && h.hDay == 27) return HolyNight.kadir;
    return null;
  }

  static HolyPeriod? periodOf(DateTime d) {
    final h = hijri(d);
    if (h.hMonth == 9) return HolyPeriod.ramadan;
    if (h.hMonth == 10 && h.hDay <= 3) return HolyPeriod.eidFitr;
    if (h.hMonth == 12 && h.hDay >= 10 && h.hDay <= 13) {
      return HolyPeriod.eidAdha;
    }
    return null;
  }

  /// Extra prayers that exist only on [d]: tarawih on Ramadan nights and the
  /// Eid prayer on the first day of each Eid.
  static List<String> extraPrayers(DateTime d) {
    final today = hijri(d);
    final tonight = hijri(_nextDay(d));
    return [
      if ((today.hMonth == 10 && today.hDay == 1) ||
          (today.hMonth == 12 && today.hDay == 10))
        PrayerNames.bayram,
      if (tonight.hMonth == 9) PrayerNames.teravih,
    ];
  }

  static List<String> prayersFor(DateTime d) => [
    ...PrayerNames.fard,
    ...extraPrayers(d),
  ];
}

enum KerahatKind { sunrise, zenith, sunset }

/// The three disliked windows: after sunrise, before noon and before sunset.
abstract final class Kerahat {
  static const window = Duration(minutes: 45);

  static (KerahatKind, DateTime end)? at(DailyPrayerTimes day, DateTime now) {
    final sunrise = day.byName(PrayerNames.gunes)?.time;
    final dhuhr = day.byName(PrayerNames.ogle)?.time;
    final maghrib = day.byName(PrayerNames.aksam)?.time;
    if (sunrise == null || dhuhr == null || maghrib == null) return null;

    bool within(DateTime a, DateTime b) => !now.isBefore(a) && now.isBefore(b);

    if (within(sunrise, sunrise.add(window))) {
      return (KerahatKind.sunrise, sunrise.add(window));
    }
    if (within(dhuhr.subtract(window), dhuhr)) {
      return (KerahatKind.zenith, dhuhr);
    }
    if (within(maghrib.subtract(window), maghrib)) {
      return (KerahatKind.sunset, maghrib);
    }
    return null;
  }
}
