import 'package:flutter_test/flutter_test.dart';
import 'package:prayly/features/game/domain/game_engine.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_time.dart';
import 'package:prayly/features/prayer_tracker/data/prayer_tracker_storage.dart';
import 'package:prayly/features/prayer_tracker/presentation/controllers/tracker_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

PrayerLocation mosque(String name) =>
    PrayerLocation(name: name, firstVisited: DateTime(2026));

DayRecords full([PrayerStatus s = PrayerStatus.kilindi]) => {
  for (final p in PrayerNames.fard) p: PrayerRecord(status: s),
};

void main() {
  final today = DateTime(2026, 12, 9); // Wednesday
  DateTime ago(int n) => DateTime(2026, 12, 9 - n);
  GameSnapshot run(
    Map<DateTime, DayRecords> log, {
    Set<DateTime> excused = const {},
  }) => GameEngine.compute(log: log, today: today, excused: excused);

  test('mosque congregation is worth 27, home 10', () {
    expect(
      GameEngine.recordXp(
        today,
        'İkindi',
        PrayerRecord(status: PrayerStatus.cemaat, location: mosque('A')),
      ),
      27,
    );
    expect(
      GameEngine.recordXp(
        today,
        'İkindi',
        const PrayerRecord(status: PrayerStatus.kilindi),
      ),
      10,
    );
  });

  group('streak', () {
    test('an unfinished today does not break it', () {
      final s = run({for (var i = 1; i <= 3; i++) ago(i): full()});
      expect(s.streak, 3);
    });

    test('a missed day resets it when there is no shield', () {
      final s = run({
        ago(5): full(),
        ago(4): full(),
        ago(2): full(),
        ago(1): full(),
      });
      expect(s.streak, 2);
      expect(s.bestStreak, 2);
    });

    test('an excused day pauses it', () {
      final s = run(
        {ago(4): full(), ago(3): full(), ago(1): full()},
        excused: {ago(2)},
      );
      expect(s.streak, 3);
    });

    test('seven full days earn a shield that absorbs one miss', () {
      final log = {for (var i = 2; i <= 9; i++) ago(i + 1): full()};
      // ago(2) is missing, ago(1) is full again.
      log[ago(1)] = full();
      final s = run(log);
      expect(s.streak, 9);
      expect(s.shields, 0);
    });
  });

  test('levels consume 100, 150, 200 ... XP', () {
    expect(GameRules.xpForLevel(1), 100);
    expect(GameRules.xpForLevel(2), 150);
    final s = run({for (var i = 0; i < 10; i++) ago(i): full()});
    var total = s.xpIntoLevel;
    for (var l = 1; l < s.level; l++) {
      total += GameRules.xpForLevel(l);
    }
    expect(total, s.xp);
  });

  test('unlogged counts only days since the first record', () {
    final u = GameEngine.unlogged({
      ago(3): full(),
      ago(1): {'Sabah': const PrayerRecord(status: PrayerStatus.kilindi)},
    }, today);
    expect(u['Sabah'], 1); // ago(2)
    expect(u['Yatsı'], 2); // ago(2) and ago(1)
  });

  group('TrackerController', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    test('undoing a record restores XP exactly', () async {
      final c = TrackerController(clock: () => today);
      await c.load();
      final start = c.game.xp;
      final up = await c.setRecord(
        today,
        'Öğle',
        PrayerStatus.cemaat,
        location: mosque('A'),
      );
      expect(up.xpGained, greaterThan(27));
      await c.setRecord(today, 'Öğle', PrayerStatus.kilindi);
      await c.setRecord(today, 'Öğle', PrayerStatus.none);
      expect(c.game.xp, start);
    });

    test('mosques survive a reload', () async {
      final c = TrackerController(clock: () => today);
      await c.load();
      await c.setRecord(
        today,
        'Öğle',
        PrayerStatus.cemaat,
        location: mosque('Yıldız'),
      );
      final again = TrackerController(clock: () => today);
      await again.load();
      expect(again.recordsOn(today)['Öğle']!.location!.name, 'Yıldız');
      expect(again.lastMosque!.name, 'Yıldız');
    });

    test('reads the old v2 format', () async {
      SharedPreferences.setMockInitialValues({
        'prayer_tracker_day_v2-2026-12-8': '{"Sabah":"cemaat"}',
      });
      final c = TrackerController(clock: () => today);
      await c.load();
      expect(c.statusOf(ago(1), 'Sabah'), PrayerStatus.cemaat);
    });

    test('making up an owed prayer pays it down', () async {
      final c = TrackerController(clock: () => today);
      await c.load();
      await c.setOwed('Sabah', 2);
      final r = await c.makeUp('Sabah');
      expect(c.owed('Sabah'), 1);
      expect(r.xpGained, GameRules.qada);
    });
  });
}
