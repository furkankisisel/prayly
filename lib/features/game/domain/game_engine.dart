import '../../prayer_times/domain/entities/prayer_time.dart';
import '../../prayer_times/domain/islamic_calendar.dart';
import '../../prayer_tracker/data/prayer_tracker_storage.dart';

/// All game progress is *derived* from the prayer log.
///
/// Nothing here is stored. Correcting or deleting a record therefore always
/// leaves XP, streaks and badges consistent, and there is no way to farm XP by
/// toggling a prayer on and off.
abstract final class GameRules {
  static const home = 10;
  static const mosqueAlone = 15;
  static const congregation = 20;
  static const mosqueCongregation = 27; // the hadith's twenty-seven degrees
  static const qada = 5;
  static const fridayBonus = 15;
  static const eidBonus = 20;
  static const newMosque = 25;
  static const fullDay = 20;
  static const fullDayOnTime = 15; // on top of [fullDay]

  /// Every seventh full day in a streak stores one shield.
  static const daysPerShield = 7;
  static const maxShields = 2;

  static int xpForLevel(int level) => 100 + 50 * (level - 1);

  /// Mosque construction stages unlock at these levels.
  static const stageLevels = [1, 2, 4, 6, 9, 12, 16, 20];
}

enum QuestMetric {
  onTime,
  congregation,
  mosque,
  morning,
  fullDays,
  friday,
  activeDays,
}

class QuestDef {
  final String id;
  final QuestMetric metric;
  final int target;
  final int xp;
  const QuestDef(this.id, this.metric, this.target, this.xp);
}

class QuestProgress {
  final QuestDef def;
  final int value;
  const QuestProgress(this.def, this.value);
  bool get done => value >= def.target;
  double get ratio => (value / def.target).clamp(0, 1).toDouble();
}

enum BadgeMetric {
  prayers,
  bestStreak,
  fullDays,
  congregation,
  morning,
  mosques,
  regular,
  friday,
  qada,
  tarawih,
}

class BadgeProgress {
  final BadgeMetric metric;
  final List<int> tiers;
  final int value;
  const BadgeProgress(this.metric, this.tiers, this.value);

  /// 0 = locked, 1..4 = bronze, silver, gold, diamond.
  int get tier => tiers.where((t) => value >= t).length;
  bool get maxed => tier == tiers.length;
  int get nextTarget => maxed ? tiers.last : tiers[tier];
  double get ratio => (value / nextTarget).clamp(0, 1).toDouble();
}

class GameSnapshot {
  final int xp;
  final int level;
  final int xpIntoLevel;
  final int xpForNext;
  final int streak;
  final int bestStreak;
  final int shields;
  final List<QuestProgress> dailyQuests;
  final List<QuestProgress> weeklyQuests;
  final List<BadgeProgress> badges;

  const GameSnapshot({
    required this.xp,
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNext,
    required this.streak,
    required this.bestStreak,
    required this.shields,
    required this.dailyQuests,
    required this.weeklyQuests,
    required this.badges,
  });

  /// 0..7, how much of the mosque has been built.
  int get stage => GameRules.stageLevels.where((l) => level >= l).length - 1;

  int? get nextStageLevel => stage + 1 < GameRules.stageLevels.length
      ? GameRules.stageLevels[stage + 1]
      : null;

  double get levelRatio => xpIntoLevel / xpForNext;

  static final empty = GameEngine.compute(log: const {}, today: DateTime(2020));
}

class _DayTally {
  int onTime = 0, logged = 0, congregation = 0, mosque = 0, qada = 0;
  bool morning = false, friday = false;

  _DayTally(DateTime day, DayRecords records) {
    for (final name in PrayerNames.fard) {
      final r = records[name];
      if (r == null || r.status == PrayerStatus.none) continue;
      logged++;
      if (r.status == PrayerStatus.kaza) {
        qada++;
        continue;
      }
      onTime++;
      if (name == PrayerNames.sabah) morning = true;
      if (r.location != null) mosque++;
      if (r.status == PrayerStatus.cemaat) {
        congregation++;
        if (name == PrayerNames.ogle && day.weekday == DateTime.friday) {
          friday = true;
        }
      }
    }
  }

  bool get full => logged == PrayerNames.fard.length;
  bool get fullOnTime => onTime == PrayerNames.fard.length;
}

abstract final class GameEngine {
  static const _dailyPool = [
    QuestDef('onTime3', QuestMetric.onTime, 3, 10),
    QuestDef('onTime5', QuestMetric.onTime, 5, 20),
    QuestDef('morning', QuestMetric.morning, 1, 15),
    QuestDef('congregation1', QuestMetric.congregation, 1, 15),
    QuestDef('congregation2', QuestMetric.congregation, 2, 25),
    QuestDef('mosque1', QuestMetric.mosque, 1, 20),
  ];

  static const _weeklyPool = [
    QuestDef('weekFriday', QuestMetric.friday, 1, 40),
    QuestDef('weekFull5', QuestMetric.fullDays, 5, 60),
    QuestDef('weekMorning4', QuestMetric.morning, 4, 60),
    QuestDef('weekCongregation7', QuestMetric.congregation, 7, 60),
    QuestDef('weekActive7', QuestMetric.activeDays, 7, 40),
  ];

  static const badgeTiers = {
    BadgeMetric.prayers: [10, 100, 500, 2000],
    BadgeMetric.bestStreak: [3, 7, 40, 100],
    BadgeMetric.fullDays: [1, 30, 120, 365],
    BadgeMetric.congregation: [5, 40, 200, 1000],
    BadgeMetric.morning: [7, 40, 150, 365],
    BadgeMetric.mosques: [1, 5, 15, 40],
    BadgeMetric.regular: [5, 40, 150, 500],
    BadgeMetric.friday: [1, 10, 40, 100],
    BadgeMetric.qada: [5, 50, 250, 1000],
    BadgeMetric.tarawih: [1, 10, 20, 29],
  };

  static DateTime _midnight(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _add(DateTime d, int n) =>
      DateTime(d.year, d.month, d.day + n);
  static DateTime weekStart(DateTime d) => _add(_midnight(d), 1 - d.weekday);

  static int _serial(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

  /// Three quests per day, rotating, the same for a given date forever.
  static List<QuestDef> dailyQuestsFor(DateTime d) {
    final s = _serial(d);
    return [
      _dailyPool[s % 2], // an on-time goal every day
      _dailyPool[2 + s % 2],
      _dailyPool[4 + (s ~/ 2) % 2],
    ];
  }

  static List<QuestDef> weeklyQuestsFor(DateTime d) {
    final w = _serial(weekStart(d)) ~/ 7;
    return [_weeklyPool[0], _weeklyPool[1 + w % 2], _weeklyPool[3 + w % 2]];
  }

  static int _measure(QuestMetric m, Iterable<_DayTally> days) {
    int sum(int Function(_DayTally) f) => days.fold(0, (a, d) => a + f(d));
    return switch (m) {
      QuestMetric.onTime => sum((d) => d.onTime),
      QuestMetric.congregation => sum((d) => d.congregation),
      QuestMetric.mosque => sum((d) => d.mosque),
      QuestMetric.morning => sum((d) => d.morning ? 1 : 0),
      QuestMetric.fullDays => sum((d) => d.full ? 1 : 0),
      QuestMetric.friday => sum((d) => d.friday ? 1 : 0),
      QuestMetric.activeDays => sum((d) => d.logged > 0 ? 1 : 0),
    };
  }

  static int recordXp(DateTime day, String prayer, PrayerRecord r) {
    final inMosque = r.location != null;
    var xp = switch (r.status) {
      PrayerStatus.none => 0,
      PrayerStatus.kaza => GameRules.qada,
      PrayerStatus.kilindi => inMosque ? GameRules.mosqueAlone : GameRules.home,
      PrayerStatus.cemaat =>
        inMosque ? GameRules.mosqueCongregation : GameRules.congregation,
    };
    if (r.status == PrayerStatus.cemaat &&
        prayer == PrayerNames.ogle &&
        day.weekday == DateTime.friday) {
      xp += GameRules.fridayBonus;
    }
    if (prayer == PrayerNames.bayram && xp > 0) xp += GameRules.eidBonus;
    return xp;
  }

  static GameSnapshot compute({
    required Map<DateTime, DayRecords> log,
    required DateTime today,
    Set<DateTime> excused = const {},
    int extraQada = 0,
  }) {
    final now = _midnight(today);
    final days = log.keys.where((d) => !d.isAfter(now)).toList()..sort();
    final tallies = {for (final d in days) d: _DayTally(d, log[d]!)};

    var xp = extraQada * GameRules.qada;
    var prayers = 0, congregation = 0, morning = 0, friday = 0;
    var fullDays = 0, qada = extraQada, tarawih = 0;
    final perMosque = <String, int>{};

    for (final d in days) {
      final t = tallies[d]!;
      prayers += t.logged;
      congregation += t.congregation;
      qada += t.qada;
      if (t.morning) morning++;
      if (t.friday) friday++;
      if (t.full) {
        fullDays++;
        xp += GameRules.fullDay;
        if (t.fullOnTime) xp += GameRules.fullDayOnTime;
      }
      for (final e in log[d]!.entries) {
        xp += recordXp(d, e.key, e.value);
        if (e.value.status == PrayerStatus.none) continue;
        if (e.key == PrayerNames.teravih) tarawih++;
        final loc = e.value.location;
        if (loc != null) {
          final n = perMosque.update(
            loc.uniqueId,
            (v) => v + 1,
            ifAbsent: () => 1,
          );
          if (n == 1) xp += GameRules.newMosque;
        }
      }
      for (final q in dailyQuestsFor(d)) {
        if (_measure(q.metric, [t]) >= q.target) xp += q.xp;
      }
    }

    Iterable<_DayTally> week(DateTime start) => [
      for (var i = 0; i < 7; i++) ?tallies[_add(start, i)],
    ];
    for (final w in {for (final d in days) weekStart(d)}) {
      for (final q in weeklyQuestsFor(w)) {
        if (_measure(q.metric, week(w)) >= q.target) xp += q.xp;
      }
    }

    // Streak: full days in a row. Excused days pause it, shields absorb a miss,
    // and an unfinished today never breaks it.
    var streak = 0, best = 0, shields = 0;
    if (days.isNotEmpty) {
      for (var d = days.first; !d.isAfter(now); d = _add(d, 1)) {
        if (tallies[d]?.full ?? false) {
          streak++;
          if (streak % GameRules.daysPerShield == 0 &&
              shields < GameRules.maxShields) {
            shields++;
          }
          if (streak > best) best = streak;
        } else if (d == now || excused.contains(d) || streak == 0) {
          continue;
        } else if (shields > 0) {
          shields--;
        } else {
          streak = 0;
        }
      }
    }

    var level = 1, into = xp;
    while (into >= GameRules.xpForLevel(level)) {
      into -= GameRules.xpForLevel(level);
      level++;
    }

    final values = {
      BadgeMetric.prayers: prayers,
      BadgeMetric.bestStreak: best,
      BadgeMetric.fullDays: fullDays,
      BadgeMetric.congregation: congregation,
      BadgeMetric.morning: morning,
      BadgeMetric.mosques: perMosque.length,
      BadgeMetric.regular: perMosque.values.fold(0, (a, b) => a > b ? a : b),
      BadgeMetric.friday: friday,
      BadgeMetric.qada: qada,
      BadgeMetric.tarawih: tarawih,
    };

    final todayTally = [?tallies[now]];
    return GameSnapshot(
      xp: xp,
      level: level,
      xpIntoLevel: into,
      xpForNext: GameRules.xpForLevel(level),
      streak: streak,
      bestStreak: best,
      shields: shields,
      dailyQuests: [
        for (final q in dailyQuestsFor(now))
          QuestProgress(q, _measure(q.metric, todayTally)),
      ],
      weeklyQuests: [
        for (final q in weeklyQuestsFor(now))
          QuestProgress(q, _measure(q.metric, week(weekStart(now)))),
      ],
      badges: [
        for (final e in badgeTiers.entries)
          BadgeProgress(e.key, e.value, values[e.key]!),
      ],
    );
  }

  /// Prayers of past, non-excused days that were never logged.
  static Map<String, int> unlogged(
    Map<DateTime, DayRecords> log,
    DateTime today, {
    Set<DateTime> excused = const {},
    int lookbackDays = 30,
  }) {
    final now = _midnight(today);
    if (log.isEmpty) return const {};
    final first = log.keys.reduce((a, b) => a.isBefore(b) ? a : b);
    final out = <String, int>{};
    for (var i = 1; i <= lookbackDays; i++) {
      final d = _add(now, -i);
      if (d.isBefore(first)) break;
      if (excused.contains(d)) continue;
      for (final p in PrayerNames.fard) {
        final s = log[d]?[p]?.status ?? PrayerStatus.none;
        if (s == PrayerStatus.none) out[p] = (out[p] ?? 0) + 1;
      }
    }
    return out;
  }

  static List<String> prayersOn(DateTime d) => IslamicCalendar.prayersFor(d);
}
