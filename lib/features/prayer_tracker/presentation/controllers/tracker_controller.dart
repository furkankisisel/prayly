import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../game/domain/game_engine.dart';
import '../../../prayer_times/domain/entities/prayer_time.dart';
import '../../data/prayer_tracker_storage.dart';

/// What a single log action earned, so the UI can celebrate it once.
class LogOutcome {
  final GameSnapshot before;
  final GameSnapshot after;
  const LogOutcome(this.before, this.after);

  int get xpGained => after.xp - before.xp;
  bool get leveledUp => after.level > before.level;
  bool get mosqueGrew => after.stage > before.stage;
  List<BadgeProgress> get newBadges => [
    for (var i = 0; i < after.badges.length; i++)
      if (after.badges[i].tier > before.badges[i].tier) after.badges[i],
  ];
}

/// Single source of truth for the prayer log across every screen.
class TrackerController extends ChangeNotifier {
  TrackerController({
    PrayerTrackerStorage? storage,
    DateTime Function()? clock,
  }) : storage = storage ?? PrayerTrackerStorage(),
       _now = clock ?? DateTime.now;

  final PrayerTrackerStorage storage;
  final DateTime Function() _now;

  Map<DateTime, DayRecords> _log = {};
  Set<DateTime> _excused = {};
  Map<String, int> _owed = {};
  Map<String, int> _done = {};
  List<PrayerLocation> mosques = [];
  bool loaded = false;

  GameSnapshot _game = GameSnapshot.empty;
  GameSnapshot get game => _game;

  Map<DateTime, DayRecords> get log => _log;
  Set<DateTime> get excused => _excused;

  DateTime get today {
    final n = _now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> load() async {
    _log = await storage.loadAll();
    _excused = await storage.loadExcused();
    final (owed, done) = await storage.loadQada();
    _owed = owed;
    _done = done;
    mosques = await storage.loadSavedLocations();
    loaded = true;
    _changed();
  }

  /// Picks up prayers marked on a home-screen widget while the app was away.
  Future<void> reload() async {
    if (!loaded) return;
    await storage.refresh();
    await load();
  }

  DayRecords recordsOn(DateTime d) =>
      _log[DateTime(d.year, d.month, d.day)] ?? const {};

  PrayerStatus statusOf(DateTime d, String prayer) =>
      recordsOn(d)[prayer]?.status ?? PrayerStatus.none;

  /// Number of the five daily prayers logged on [d].
  int loggedOn(DateTime d) => PrayerNames.fard
      .where((p) => statusOf(d, p) != PrayerStatus.none)
      .length;

  /// Most recently used mosque, offered as the one-tap default.
  PrayerLocation? get lastMosque {
    final days = _log.keys.toList()..sort((a, b) => b.compareTo(a));
    for (final d in days) {
      for (final p in PrayerNames.fard.reversed) {
        final l = _log[d]![p]?.location;
        if (l != null) return l;
      }
    }
    return mosques.lastOrNull;
  }

  Future<LogOutcome> setRecord(
    DateTime date,
    String prayer,
    PrayerStatus status, {
    PrayerLocation? location,
  }) async {
    final before = _game;
    final day = DateTime(date.year, date.month, date.day);
    final records = {...?_log[day]};
    if (status == PrayerStatus.none) {
      records.remove(prayer);
    } else {
      records[prayer] = PrayerRecord(
        status: status,
        location: location,
        recordedAt: _now(),
      );
    }
    _log[day] = records;
    _changed();
    if (location != null && await storage.saveLocation(location)) {
      mosques = await storage.loadSavedLocations();
      notifyListeners();
    }
    await storage.saveDay(day, records);
    return LogOutcome(before, _game);
  }

  bool isExcused(DateTime d) =>
      _excused.contains(DateTime(d.year, d.month, d.day));

  Future<void> toggleExcused(DateTime d) async {
    final day = DateTime(d.year, d.month, d.day);
    if (!_excused.remove(day)) _excused.add(day);
    _changed();
    await storage.saveExcused(_excused);
  }

  // Qada ledger ---------------------------------------------------------------

  int owed(String prayer) => _owed[prayer] ?? 0;
  int get totalOwed => _owed.values.fold(0, (a, b) => a + b);
  int get totalMadeUp => _done.values.fold(0, (a, b) => a + b);

  Future<void> setOwed(String prayer, int count) async {
    _owed[prayer] = count < 0 ? 0 : count;
    notifyListeners();
    await storage.saveQada(_owed, _done);
  }

  /// Marks one owed prayer as made up.
  Future<LogOutcome> makeUp(String prayer) async {
    final before = _game;
    if (owed(prayer) == 0) return LogOutcome(before, before);
    _owed[prayer] = owed(prayer) - 1;
    _done[prayer] = (_done[prayer] ?? 0) + 1;
    _changed();
    await storage.saveQada(_owed, _done);
    return LogOutcome(before, _game);
  }

  Map<String, int> get unlogged =>
      GameEngine.unlogged(_log, today, excused: _excused);

  void _changed() {
    _game = GameEngine.compute(
      log: _log,
      today: today,
      excused: _excused,
      extraQada: totalMadeUp,
    );
    notifyListeners();
    unawaited(_publishToWidgets());
  }

  Future<void> _publishToWidgets() async {
    try {
      // The marks themselves are read from the log; only the part of the game
      // the widgets draw has to be computed here.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'widget_tracker_v2',
        jsonEncode({'stage': _game.stage}),
      );
      await const MethodChannel(
        'home_widgets',
      ).invokeMethod<void>('refreshPrayerTracker');
    } on MissingPluginException {
      // Platforms without home-screen widgets.
    } catch (e) {
      debugPrint('Tracker widget update failed: $e');
    }
  }
}
