import 'package:flutter_test/flutter_test.dart';
import 'package:prayly/features/prayer_times/domain/entities/daily_prayer_times.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_place.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_time.dart';
import 'package:prayly/features/prayer_times/domain/islamic_calendar.dart';
import 'package:prayly/features/prayer_times/domain/prayer_calculator.dart';

int _min(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

void main() {
  const calc = PrayerCalculator();
  PrayerPlace tr(double lat, double lon) =>
      PrayerPlace(lat: lat, lon: lon, timezone: 'Europe/Istanbul');

  // Reference values: api.aladhan.com, method 13 (Diyanet).
  final cases = {
    'İstanbul, winter': (
      tr(41.0082, 28.9784),
      DateTime(2026, 12, 13),
      ['06:41', '08:13', '13:03', '15:23', '17:43', '19:10'],
    ),
    'Ankara, solstice': (
      tr(39.9334, 32.8597),
      DateTime(2026, 6, 21),
      ['03:17', '05:13', '12:55', '16:53', '20:28', '22:15'],
    ),
    'Antalya, equinox': (
      tr(36.8969, 30.7133),
      DateTime(2026, 3, 20),
      ['05:34', '06:54', '13:10', '16:35', '19:16', '20:30'],
    ),
  };

  for (final e in cases.entries) {
    test('matches Diyanet reference: ${e.key}', () {
      final (place, date, ref) = e.value;
      final day = calc.forDate(place, date);
      const names = [
        PrayerNames.imsak,
        PrayerNames.gunes,
        PrayerNames.ogle,
        PrayerNames.ikindi,
        PrayerNames.aksam,
        PrayerNames.yatsi,
      ];
      for (var i = 0; i < names.length; i++) {
        expect(
          _min(day.byName(names[i])!.clock),
          closeTo(_min(ref[i]), 1),
          reason: names[i],
        );
      }
    });
  }

  test('a remote city shows its own wall clock', () {
    const berlin = PrayerPlace(
      lat: 52.52,
      lon: 13.405,
      timezone: 'Europe/Berlin',
    );
    final noon = calc.forDate(berlin, DateTime(2026, 12, 13)).byName('Öğle')!;
    expect(_min(noon.clock), closeTo(_min('12:06'), 6));
  });

  test('qibla bearing from İstanbul is about 151.6 degrees', () {
    expect(PrayerPlace.istanbul.qiblaBearing, closeTo(151.6, 0.3));
  });

  group('Kerahat', () {
    final day = DailyPrayerTimes(
      date: DateTime(2026, 1, 1),
      times: [
        PrayerTime('İmsak', DateTime(2026, 1, 1, 6, 30)),
        PrayerTime('Sabah', DateTime(2026, 1, 1, 7)),
        PrayerTime('Güneş', DateTime(2026, 1, 1, 8)),
        PrayerTime('Öğle', DateTime(2026, 1, 1, 13)),
        PrayerTime('İkindi', DateTime(2026, 1, 1, 15, 30)),
        PrayerTime('Akşam', DateTime(2026, 1, 1, 17, 50)),
        PrayerTime('Yatsı', DateTime(2026, 1, 1, 19, 15)),
      ],
    );
    KerahatKind? at(int h, int m) =>
        Kerahat.at(day, DateTime(2026, 1, 1, h, m))?.$1;

    test('fajr time itself is not disliked', () => expect(at(7, 10), isNull));
    test('after sunrise', () => expect(at(8, 10), KerahatKind.sunrise));
    test('before noon', () => expect(at(12, 30), KerahatKind.zenith));
    test('before asr is fine', () => expect(at(15, 0), isNull));
    test('before sunset', () => expect(at(17, 20), KerahatKind.sunset));
  });

  group('IslamicCalendar', () {
    DateTime? find(HolyNight n, DateTime from, DateTime to) {
      for (
        var d = from;
        d.isBefore(to);
        d = DateTime(d.year, d.month, d.day + 1)
      ) {
        if (IslamicCalendar.nightOf(d) == n) return d;
      }
      return null;
    }

    // Official Diyanet dates; Umm al-Qura may differ by a day.
    final official = {
      HolyNight.mirac: DateTime(2026, 1, 15),
      HolyNight.berat: DateTime(2026, 2, 2),
      HolyNight.kadir: DateTime(2026, 3, 16),
      HolyNight.mevlid: DateTime(2026, 8, 24),
      HolyNight.regaip: DateTime(2026, 12, 10),
    };
    for (final e in official.entries) {
      test('${e.key.name} 2026', () {
        final found = find(e.key, DateTime(2026), DateTime(2027));
        expect(found, isNotNull);
        expect(found!.difference(e.value).inHours.abs(), lessThanOrEqualTo(25));
      });
    }

    test('Eid prayer appears once per Eid, tarawih all Ramadan', () {
      var eid = 0, tarawih = 0;
      for (var i = 0; i < 365; i++) {
        final x = IslamicCalendar.extraPrayers(DateTime(2026, 1, 1 + i));
        if (x.contains('Bayram')) eid++;
        if (x.contains('Teravih')) tarawih++;
      }
      expect(eid, 2);
      expect(tarawih, inInclusiveRange(29, 30));
    });
  });
}
