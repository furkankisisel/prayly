import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../gen_l10n/app_localizations.dart';
import '../../../../shared/l10n_ext.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/place_suggestions_service.dart';
import '../../data/services/prayer_times_cache.dart';
import '../../domain/entities/daily_prayer_times.dart';
import '../../domain/entities/prayer_place.dart';
import '../../domain/entities/prayer_time.dart';
import '../../domain/islamic_calendar.dart';
import '../../domain/prayer_calculator.dart';

enum LocationProblem { serviceOff, denied, deniedForever, failed }

/// Owns the selected place and everything derived from it: today's times, the
/// running countdown, alarms, home-screen widgets and the watch.
///
/// Listeners are notified when something visible changes (prayer rollover, a
/// new minute, a setting). Per-second countdown ticks go through [remaining].
class PrayerTimesController extends ChangeNotifier {
  PrayerTimesController({
    PrayerTimesCacheService? cache,
    PrayerNotificationService? notifications,
    this.calculator = const PrayerCalculator(),
    DateTime Function()? clock,
  }) : cache = cache ?? PrayerTimesCacheService(),
       notifications = notifications ?? PrayerNotificationService(),
       _now = clock ?? DateTime.now;

  static const _alarmDays = 10;

  /// Widgets and the watch keep working this long without opening the app.
  static const _publishedDays = 30;

  final PrayerTimesCacheService cache;
  final PrayerNotificationService notifications;
  final PrayerCalculator calculator;
  final DateTime Function() _now;

  PrayerPlace _place = PrayerPlace.istanbul;
  PrayerPlace get place => _place;

  CalcMethod _method = CalcMethod.diyanet;
  CalcMethod get method => _method;

  DailyPrayerTimes? _today;
  DailyPrayerTimes? _tomorrow;

  DailyPrayerTimes get today => _today ??= _day(todayDate);
  DailyPrayerTimes get tomorrow => _tomorrow ??= _day(
    DateTime(todayDate.year, todayDate.month, todayDate.day + 1),
  );
  DateTime get todayDate => calculator.dateAt(_place, _now());

  PrayerTime get next => today.nextAfter(_now()) ?? tomorrow.times.first;

  /// The next of the five daily prayers (skipping imsak and sunrise).
  PrayerTime get nextFard {
    final now = _now();
    return [...today.times, ...tomorrow.times].firstWhere(
      (t) => PrayerNames.fard.contains(t.name) && t.time.isAfter(now),
    );
  }

  /// The prayer period we are inside of right now.
  PrayerTime get current {
    final now = _now();
    for (final t in today.times.reversed) {
      if (!t.time.isAfter(now)) return t;
    }
    // Before dawn it is still last night's Isha period.
    return _day(
      DateTime(todayDate.year, todayDate.month, todayDate.day - 1),
    ).times.last;
  }

  final ValueNotifier<Duration> remaining = ValueNotifier(Duration.zero);

  bool locating = false;
  LocationProblem? locationProblem;

  AppLocalizations _l10n = lookupAppLocalizations(const Locale('tr'));

  // Notification preferences --------------------------------------------------
  bool notifyOnTime = true;
  bool notifyPre = false;
  int notifyPreMinutes = 10;
  bool notificationsPaused = false;
  bool inPrayerMode = false;
  PrayerNotificationSound currentSound = PrayerNotificationSound.system;
  final int inPrayerDelayMinutes = 5;
  Map<String, Map<String, dynamic>> perPrayerNotif = {};

  Timer? _ticker;
  String _lastTickKey = '';
  bool _disposed = false;

  DailyPrayerTimes _day(DateTime d) =>
      calculator.forDate(_place, d, method: _method);

  DailyPrayerTimes dayFor(DateTime d) => _day(d);

  Future<void> start() async {
    final settings = await cache.loadNotificationSettings();
    notifyOnTime = settings.$1;
    notifyPre = settings.$2;
    notifyPreMinutes = settings.$3;
    perPrayerNotif = await cache.loadPerPrayerNotificationSettings();
    notificationsPaused = await cache.loadPaused();
    final soundId = await cache.loadSound();
    currentSound = PrayerNotificationSound.values.firstWhere(
      (e) => e.id == soundId,
      orElse: () => PrayerNotificationSound.system,
    );
    _method = CalcMethod.fromId(
      await cache.loadMethod() ?? CalcMethod.diyanet.id,
    );

    final saved = await cache.loadPlace();
    if (saved != null) _place = saved;
    inPrayerMode = await _isSilenced();
    _recalculate();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    await notifications.requestPermission();

    if (saved == null) {
      final legacy = await cache.loadLegacyCity();
      if (legacy != null) {
        await _restoreLegacyCity(legacy);
      } else {
        await useDeviceLocation();
      }
    } else if (saved.isGps) {
      // Show saved times at once, then follow the user if they travelled.
      unawaited(useDeviceLocation(silent: true));
    }
  }

  Future<void> _restoreLegacyCity(String city) async {
    try {
      final hits = await PlaceSuggestionsService.instance.fetch(city);
      if (hits.isNotEmpty) await selectPlace(hits.first);
    } catch (_) {
      // Offline: İstanbul stays visible and we retry on the next launch.
    }
  }

  void setLocale(Locale locale) {
    if (_l10n.localeName == locale.languageCode) return;
    _l10n = lookupAppLocalizations(Locale(locale.languageCode));
    _publish();
  }

  Future<void> selectPlace(PrayerPlace place) async {
    _place = place;
    locationProblem = null;
    await cache.savePlace(place);
    _recalculate();
  }

  /// Switches to GPS. With [silent] failures keep the last known place quietly.
  Future<bool> useDeviceLocation({bool silent = false}) async {
    if (!silent) {
      locating = true;
      locationProblem = null;
      notifyListeners();
    }
    LocationProblem? problem;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        problem = LocationProblem.serviceOff;
      } else {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied && !silent) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.deniedForever) {
          problem = LocationProblem.deniedForever;
        } else if (perm == LocationPermission.denied) {
          problem = LocationProblem.denied;
        } else {
          final pos = await _position();
          await _adoptPosition(pos.latitude, pos.longitude);
        }
      }
    } catch (e) {
      debugPrint('Location failed: $e');
      problem = LocationProblem.failed;
    }
    if (_disposed) return false;
    locating = false;
    if (!silent) locationProblem = problem;
    notifyListeners();
    return problem == null;
  }

  /// Wi-Fi and cell towers answer fast; GPS is the fallback where there are
  /// none, for example on a phone without mobile data.
  Future<Position> _position() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } on TimeoutException {
      return await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              timeLimit: Duration(seconds: 20),
            ),
          );
    }
  }

  Future<void> _adoptPosition(double lat, double lon) async {
    final moved = _place.distanceMeters(lat, lon);
    final stay = _place.isGps && moved < 2000 && _place.city != null;
    var place = PrayerPlace(
      lat: lat,
      lon: lon,
      isGps: true,
      city: stay ? _place.city : null,
      country: stay ? _place.country : null,
    );
    if (!stay) {
      try {
        await geo.setLocaleIdentifier(_l10n.localeName);
        final marks = await geo.placemarkFromCoordinates(lat, lon);
        if (marks.isNotEmpty) {
          final m = marks.first;
          String? pick(List<String?> xs) =>
              xs.where((x) => x != null && x.isNotEmpty).firstOrNull;
          place = place.copyWith(
            city: pick([m.subAdministrativeArea, m.locality, m.administrativeArea]),
            country: pick([m.administrativeArea, m.country]),
          );
        }
      } catch (_) {
        // A missing label is fine; the UI falls back to "current location".
      }
    }
    if (_disposed) return;
    await selectPlace(place);
  }

  Future<void> changeMethod(CalcMethod m) async {
    if (_method == m) return;
    _method = m;
    await cache.saveMethod(m.id);
    _recalculate();
  }

  void _recalculate() {
    if (_disposed) return;
    _today = null;
    _tomorrow = null;
    _lastTickKey = '';
    _tick();
    _publish();
  }

  void _tick() {
    if (_disposed) return;
    if (_today != null && _today!.date != todayDate) {
      // Midnight rollover: slide the schedule window forward.
      _today = null;
      _tomorrow = null;
      _publish();
    }
    final now = _now();
    final n = next;
    remaining.value = n.time.difference(now);
    final key = '${n.name}|${n.time}|${now.hour}:${now.minute}';
    if (key != _lastTickKey) {
      _lastTickKey = key;
      notifyListeners();
    }
  }

  /// Pushes the schedule to everything that outlives the app process.
  void _publish() {
    final days = calculator.forDays(
      _place,
      todayDate,
      _publishedDays,
      method: _method,
    );
    unawaited(
      notifications.sync(
        days.take(_alarmDays).toList(),
        NotificationPrefs(
          paused: notificationsPaused,
          onTime: notifyOnTime,
          pre: notifyPre,
          preMinutes: notifyPreMinutes,
          sound: currentSound,
          perPrayer: perPrayerNotif,
          delaySoon: inPrayerMode
              ? Duration(minutes: inPrayerDelayMinutes)
              : null,
        ),
        _l10n,
      ),
    );
    unawaited(_publishToWidgets(days));
  }

  Future<void> _publishToWidgets(List<DailyPrayerTimes> days) async {
    try {
      final dayFmt = DateFormat('yyyy-MM-dd', 'en');
      final payload = jsonEncode({
        'city': _place.city ?? _l10n.currentLocation,
        'lat': _place.lat,
        'lon': _place.lon,
        'qibla': _place.qiblaBearing,
        'days': [
          for (final d in days)
            {
              'd': dayFmt.format(d.date),
              't': [
                for (final t in d.times)
                  {
                    'n': t.name,
                    'l': localizedPrayer(_l10n, t.name),
                    'e': t.time.millisecondsSinceEpoch,
                    'c': t.clock,
                  },
              ],
            },
        ],
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('widget_schedule_v2', payload);
      await const MethodChannel(
        'home_widgets',
      ).invokeMethod<void>('refreshPrayerTimes');
    } on MissingPluginException {
      // Platforms without home-screen widgets.
    } catch (e) {
      debugPrint('Widget update failed: $e');
    }
  }

  static String formatCountdown(Duration d) {
    if (d.isNegative) d = Duration.zero;
    String two(int v) => v.toString().padLeft(2, '0');
    final m = two(d.inMinutes.remainder(60));
    final s = two(d.inSeconds.remainder(60));
    return d.inHours > 0 ? '${d.inHours}:$m:$s' : '$m:$s';
  }

  (KerahatKind, DateTime)? get kerahat => Kerahat.at(today, _now());

  HolyNight? get holyNight => IslamicCalendar.nightOf(todayDate);

  // Settings ------------------------------------------------------------------

  Future<void> updateNotificationSettings({
    bool? onTime,
    bool? pre,
    int? preMinutes,
  }) async {
    notifyOnTime = onTime ?? notifyOnTime;
    notifyPre = pre ?? notifyPre;
    notifyPreMinutes = preMinutes ?? notifyPreMinutes;
    await cache.saveNotificationSettings(
      onTime: notifyOnTime,
      pre: notifyPre,
      preMinutes: notifyPreMinutes,
    );
    _settingsChanged();
  }

  Future<void> togglePauseNotifications() async {
    notificationsPaused = !notificationsPaused;
    await cache.savePaused(notificationsPaused);
    _settingsChanged();
  }

  void toggleInPrayerMode() {
    inPrayerMode = !inPrayerMode;
    unawaited(_applyRingerMode());
    _settingsChanged();
  }

  static const _ringerChannel = MethodChannel('device_ringer');

  /// The native side remembers what it silenced, so a killed app can never
  /// leave the phone muted without showing it.
  Future<bool> _isSilenced() async {
    try {
      return await _ringerChannel.invokeMethod<bool>('isSilenced') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _applyRingerMode() async {
    try {
      await _ringerChannel.invokeMethod<void>(
        inPrayerMode ? 'silence' : 'restore',
      );
    } catch (e) {
      debugPrint('Ringer mode not changed: $e');
    }
  }

  Future<void> updatePerPrayerNotification(
    String prayerName, {
    bool? onTime,
    bool? pre,
    int? preMinutes,
    String? sound,
    String? soundOnTime,
    String? soundPre,
  }) => _editPerPrayer(prayerName, (m) {
    if (onTime != null) m['onTime'] = onTime;
    if (pre != null) m['pre'] = pre;
    if (preMinutes != null) m['preMinutes'] = preMinutes;
    if (sound != null) m['sound'] = sound;
    if (soundOnTime != null) m['soundOnTime'] = soundOnTime;
    if (soundPre != null) m['soundPre'] = soundPre;
  });

  Future<void> clearPerPrayerOverrides(String prayerName) =>
      _editPerPrayer(prayerName, (m) => m.clear());

  Future<void> clearPerPrayerSoundOnTime(String prayerName) =>
      _editPerPrayer(prayerName, (m) => m.remove('soundOnTime'));

  Future<void> clearPerPrayerSoundPre(String prayerName) =>
      _editPerPrayer(prayerName, (m) => m.remove('soundPre'));

  Future<void> _editPerPrayer(
    String prayerName,
    void Function(Map<String, dynamic>) edit,
  ) async {
    final m = {...?perPrayerNotif[prayerName]};
    edit(m);
    if (m.isEmpty) {
      perPrayerNotif.remove(prayerName);
    } else {
      perPrayerNotif[prayerName] = m;
    }
    await cache.savePerPrayerNotificationSettings(perPrayerNotif);
    _settingsChanged();
  }

  Future<void> changeSound(PrayerNotificationSound sound) async {
    currentSound = sound;
    await cache.saveSound(sound.id);
    _settingsChanged();
  }

  void _settingsChanged() {
    _publish();
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    remaining.dispose();
    super.dispose();
  }
}
