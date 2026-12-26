import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:prayly/features/companion/data/companion_api.dart';
import 'package:prayly/features/companion/domain/companion_models.dart';
import 'package:prayly/features/mosques/data/mosque_service.dart';
import 'package:prayly/features/mosques/domain/mosque.dart';
import 'package:prayly/features/prayer_times/data/services/notification_service.dart';
import 'package:prayly/features/prayer_times/data/services/place_suggestions_service.dart';
import 'package:prayly/features/prayer_times/domain/entities/daily_prayer_times.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_place.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_time.dart';
import 'package:prayly/features/qibla/presentation/pages/qibla_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response json(Object? body, [int status = 200]) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('notification plan', () {
    final now = DateTime(2026, 1, 1, 12);
    DailyPrayerTimes day(int d) => DailyPrayerTimes(
      date: DateTime(2026, 1, d),
      times: [
        PrayerTime(PrayerNames.sabah, DateTime(2026, 1, d, 7)),
        PrayerTime(PrayerNames.ogle, DateTime(2026, 1, d, 13)),
        PrayerTime(PrayerNames.aksam, DateTime(2026, 1, d, 18)),
      ],
    );

    test('covers the coming days and skips what has passed', () {
      final p = PrayerNotificationService.plan(
        [day(1), day(2)],
        const NotificationPrefs(),
        now,
      );
      expect(p.length, 5);
      expect(p.first.prayer.name, PrayerNames.ogle);
      expect(p.map((e) => e.id).toSet().length, 5);
    });

    test('pausing cancels everything', () {
      expect(
        PrayerNotificationService.plan(
          [day(1)],
          const NotificationPrefs(paused: true),
          now,
        ),
        isEmpty,
      );
    });

    test('per-prayer choices win over the general ones', () {
      final p = PrayerNotificationService.plan(
        [day(1)],
        const NotificationPrefs(
          perPrayer: {
            PrayerNames.ogle: {'onTime': false, 'pre': true, 'preMinutes': 20},
          },
        ),
        now,
      );
      expect(p.map((e) => (e.prayer.name, e.minutesBefore)), [
        (PrayerNames.ogle, 20),
        (PrayerNames.aksam, null),
      ]);
      expect(p.first.at, DateTime(2026, 1, 1, 12, 40));
    });

    test('only the soonest alarms are kept when the OS has a limit', () {
      final p = PrayerNotificationService.plan(
        [day(1), day(2), day(3)],
        const NotificationPrefs(),
        now,
        limit: 2,
      );
      expect(p.map((e) => e.at.hour), [13, 18]);
    });
  });

  group('mosque search', () {
    const ankara = PrayerPlace(lat: 39.92, lon: 32.85);
    Map<String, Object?> hit(int id, String name, String cc, double lat) => {
      'properties': {
        'osm_type': 'N',
        'osm_id': id,
        'name': name,
        'countrycode': cc,
      },
      'geometry': {
        'coordinates': [32.85, lat],
      },
    };

    test(
      'keeps mosques, drops churches, merges doubles, sorts by distance',
      () {
        final found = MosqueService.parsePhoton(
          jsonEncode({
            'features': [
              hit(1, 'Uzak Camii', 'TR', 39.94),
              hit(2, 'Merkez Camii', 'TR', 39.921),
              hit(3, 'Merkez Camii', 'TR', 39.9211),
              hit(4, 'Aziz Pavlus Kilisesi', 'TR', 39.922),
              hit(5, 'Hacı Bayram Veli', 'TR', 39.93),
              hit(6, 'St. Mary', 'DE', 39.922),
            ],
          }),
          ankara,
        );
        expect(found.map((m) => m.name), [
          'Merkez Camii',
          'Hacı Bayram Veli',
          'Uzak Camii',
        ]);
      },
    );

    test(
      'falls back to Overpass, and the result is available offline',
      () async {
        final service = MosqueService(
          client: MockClient((r) async {
            if (r.url.host.contains('photon')) return json({}, 503);
            return json({
              'elements': [
                {
                  'type': 'way',
                  'id': 9,
                  'center': {'lat': 39.921, 'lon': 32.85},
                  'tags': {'name': 'Kocatepe Camii'},
                },
              ],
            });
          }),
        );
        expect((await service.nearby(ankara)).single.name, 'Kocatepe Camii');
        final offline = MosqueService(
          client: MockClient(
            (_) async => throw http.ClientException('offline'),
          ),
        );
        expect((await offline.cached(ankara))!.single.name, 'Kocatepe Camii');
        await expectLater(
          offline.nearby(ankara),
          throwsA(isA<http.ClientException>()),
        );
      },
    );

    test('tells whether you can still make it on foot', () {
      expect(
        reachFor(10, const Duration(minutes: 40)).reach,
        Reach.comfortable,
      );
      expect(reachFor(10, const Duration(minutes: 11)).reach, Reach.leaveNow);
      expect(reachFor(10, const Duration(minutes: 5)).reach, Reach.late);
    });
  });

  test('city search puts the well-known place first', () async {
    Map<String, Object?> r(String name, String cc, int? pop) => {
      'name': name,
      'latitude': 1,
      'longitude': 1,
      'country_code': cc,
      'population': pop,
    };
    final service = PlaceSuggestionsService(
      client: MockClient(
        (_) async => json({
          'results': [
            r('Kadīk', 'SY', null),
            r('Kadika', 'IN', 2000),
            r('Kadıköy', 'TR', 467919),
          ],
        }),
      ),
    );
    expect((await service.fetch('Kadik')).first.city, 'Kadıköy');
  });

  group('companion api', () {
    CompanionApi api(Future<http.Response> Function(http.Request) rpc) =>
        CompanionApi(
          url: 'https://example.test',
          anonKey: 'anon',
          client: MockClient((r) async {
            if (r.url.path == '/auth/v1/signup') {
              return json({
                'access_token': 'jwt',
                'refresh_token': 'r',
                'expires_in': 3600,
              });
            }
            return rpc(r);
          }),
        );

    test('is off until a server is configured', () {
      expect(CompanionApi().configured, isFalse);
    });

    test('sends only a coarse location and parses plans', () async {
      late Map<String, dynamic> sent;
      final plans = await api((r) async {
        sent = jsonDecode(r.body) as Map<String, dynamic>;
        expect(r.headers['Authorization'], 'Bearer jwt');
        return json([
          {
            'id': 'p1',
            'mosque_name': 'Merkez Camii',
            'lat': 39.92,
            'lon': 32.85,
            'prayer': PrayerNames.yatsi,
            'meet_at': '2026-01-01T17:00:00Z',
            'spot': 'gate',
            'mine': false,
            'joined': true,
            'members': [
              {'id': 'u1', 'name': 'Ali', 'signal': 'onMyWay'},
              {'id': 'u2', 'name': 'Can', 'signal': null},
            ],
          },
        ]);
      }).nearby(39.92077, 32.85411);
      expect(sent, {'p_lat': 39.92, 'p_lon': 32.85});
      expect(plans.single.spot, MeetSpot.gate);
      expect(plans.single.members.first.signal, Signal.onMyWay);
      expect(plans.single.members.last.signal, isNull);
    });

    test('passes the server error code on', () {
      expect(
        api((_) async => json({'message': 'plan_full'}, 400)).join('p1'),
        throwsA(
          isA<CompanionException>().having((e) => e.code, 'code', 'plan_full'),
        ),
      );
    });
  });

  test('the qibla turn always takes the short way round', () {
    expect(turnTo(10, 350), 20);
    expect(turnTo(350, 10), -20);
    expect(turnTo(151, 151), 0);
  });
}
