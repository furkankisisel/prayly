import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../../../../gen_l10n/app_localizations.dart';
import '../../../../shared/l10n_ext.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_10y.dart' as tzdata;
import '../../domain/entities/prayer_time.dart';
import '../../domain/entities/daily_prayer_times.dart';

/// Notification sounds. The name is what gets stored, so never rename one.
///
/// Those with a [file] exist twice: assets/sounds (preview in the app) and
/// Android's res/raw (the alert). docs/SESLER.md says where each is from.
enum PrayerNotificationSound {
  system,

  // Recorded calls to prayer: the last takbir and "la ilaha illallah".
  ezan('sound_ezan'),
  ezanShort('sound_ezan_short'),
  ezanBeyoglu('sound_ezan_beyoglu'),
  ezanKalkan('sound_ezan_kalkan'),
  ezanKalkanYatsi('sound_ezan_kalkan_yatsi'),
  ezanAsim('sound_ezan_asim'),
  ezanKalkanSabah('sound_ezan_kalkan_sabah'),
  ezanGocek('sound_ezan_gocek'),
  ezanGocek2('sound_ezan_gocek2'),
  ezanMardin('sound_ezan_mardin'),

  // Made by scripts/make_sounds.py.
  ney('sound_ney'),
  kanunMelody('sound_kanun'),
  ud('sound_ud'),
  kalimba('sound_kalimba'),
  bowl('sound_bowl'),
  glass('sound_glass'),
  chimes('sound_chimes'),
  water('sound_water'),
  birds('sound_birds'),
  drum('sound_drum'),
  pixelTune('sound_pixel'),
  longNey('sound_long_ney'),

  // The short beeps of the first versions.
  softBell,
  softBellAlt,
  shortAdhan,
  natureBell,
  gentleChime,
  qanun,
  single8,
  twoNoteA,
  twoNoteB,
  softMix,
  warm8bitAlt,
  clearSound,
  systemAlarm,
  systemNotification,
  systemRingtone;

  final String? file;
  const PrayerNotificationSound([this.file]);
}

extension PrayerNotificationSoundX on PrayerNotificationSound {
  bool get isEzan => file?.startsWith('sound_ezan') ?? false;

  String get id => name; // prefs anahtarı olarak

  /// Localized display name using current locale from context.
  String displayName(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (this) {
      case PrayerNotificationSound.system:
        return l10n.soundNameSystem;
      case PrayerNotificationSound.ezan:
        return l10n.soundEzan;
      case PrayerNotificationSound.ezanShort:
        return l10n.soundEzanShort;
      case PrayerNotificationSound.ezanBeyoglu:
        return l10n.soundEzanBeyoglu;
      case PrayerNotificationSound.ezanKalkan:
        return l10n.soundEzanKalkan;
      case PrayerNotificationSound.ezanKalkanYatsi:
        return l10n.soundEzanKalkanYatsi;
      case PrayerNotificationSound.ezanAsim:
        return l10n.soundEzanAsim;
      case PrayerNotificationSound.ezanKalkanSabah:
        return l10n.soundEzanKalkanSabah;
      case PrayerNotificationSound.ezanGocek:
        return l10n.soundEzanGocek;
      case PrayerNotificationSound.ezanGocek2:
        return l10n.soundEzanGocek2;
      case PrayerNotificationSound.ezanMardin:
        return l10n.soundEzanMardin;
      case PrayerNotificationSound.ney:
        return l10n.soundNey;
      case PrayerNotificationSound.kanunMelody:
        return l10n.soundKanunMelody;
      case PrayerNotificationSound.ud:
        return l10n.soundUd;
      case PrayerNotificationSound.kalimba:
        return l10n.soundKalimba;
      case PrayerNotificationSound.bowl:
        return l10n.soundBowl;
      case PrayerNotificationSound.glass:
        return l10n.soundGlass;
      case PrayerNotificationSound.chimes:
        return l10n.soundChimes;
      case PrayerNotificationSound.water:
        return l10n.soundWater;
      case PrayerNotificationSound.birds:
        return l10n.soundBirds;
      case PrayerNotificationSound.drum:
        return l10n.soundDrum;
      case PrayerNotificationSound.pixelTune:
        return l10n.soundPixelTune;
      case PrayerNotificationSound.longNey:
        return l10n.soundLongNey;
      case PrayerNotificationSound.softBell:
        return l10n.soundNameSoftBell;
      case PrayerNotificationSound.softBellAlt:
        return l10n.soundNameSoftBellAlt;
      case PrayerNotificationSound.shortAdhan:
        return l10n.soundNameShortAdhan;
      case PrayerNotificationSound.natureBell:
        return l10n.soundNameNatureBell;
      case PrayerNotificationSound.gentleChime:
        return l10n.soundNameGentleChime;
      case PrayerNotificationSound.qanun:
        return l10n.soundNameQanun;
      case PrayerNotificationSound.single8:
        return l10n.soundNameSingle8;
      case PrayerNotificationSound.twoNoteA:
        return l10n.soundNameTwoNoteA;
      case PrayerNotificationSound.twoNoteB:
        return l10n.soundNameTwoNoteB;
      case PrayerNotificationSound.softMix:
        return l10n.soundNameSoftMix;
      case PrayerNotificationSound.warm8bitAlt:
        return l10n.soundNameWarm8bitAlt;
      case PrayerNotificationSound.clearSound:
        return l10n.soundNameClearSound;
      case PrayerNotificationSound.systemAlarm:
        return l10n.soundNameSystemAlarm;
      case PrayerNotificationSound.systemNotification:
        return l10n.soundNameSystemNotification;
      case PrayerNotificationSound.systemRingtone:
        return l10n.soundNameSystemRingtone;
    }
  }

  /// Android raw resource adı (uzantısız). system durumunda null.
  String? get androidRawName {
    switch (this) {
      case PrayerNotificationSound.system:
      case PrayerNotificationSound.systemAlarm:
      case PrayerNotificationSound.systemNotification:
      case PrayerNotificationSound.systemRingtone:
        return null;
      case PrayerNotificationSound.ezan:
      case PrayerNotificationSound.ezanShort:
      case PrayerNotificationSound.ezanBeyoglu:
      case PrayerNotificationSound.ezanKalkan:
      case PrayerNotificationSound.ezanKalkanYatsi:
      case PrayerNotificationSound.ezanAsim:
      case PrayerNotificationSound.ezanKalkanSabah:
      case PrayerNotificationSound.ezanGocek:
      case PrayerNotificationSound.ezanGocek2:
      case PrayerNotificationSound.ezanMardin:
      case PrayerNotificationSound.ney:
      case PrayerNotificationSound.kanunMelody:
      case PrayerNotificationSound.ud:
      case PrayerNotificationSound.kalimba:
      case PrayerNotificationSound.bowl:
      case PrayerNotificationSound.glass:
      case PrayerNotificationSound.chimes:
      case PrayerNotificationSound.water:
      case PrayerNotificationSound.birds:
      case PrayerNotificationSound.drum:
      case PrayerNotificationSound.pixelTune:
      case PrayerNotificationSound.longNey:
        return file;
      case PrayerNotificationSound.softBell:
        return 'snd_0_4_second_soft_8_bi_2_1757184395518';
      case PrayerNotificationSound.softBellAlt:
        return 'snd_0_4_second_soft_8_bi_3_1757184395483';
      case PrayerNotificationSound.shortAdhan:
        return 'snd_1_second_warm_8_bit_1757184359004';
      case PrayerNotificationSound.natureBell:
        return 'snd_0_5_second_cheerful_2_1757184376408';
      case PrayerNotificationSound.gentleChime:
        return 'snd_0_6_second_airy_8_bi_3_1757184382045';
      case PrayerNotificationSound.qanun:
        return 'snd_0_5_second_qanun_str_2_1757184432228';
      case PrayerNotificationSound.single8:
        return 'snd_0_5_second_single_8_3_1757184394621';
      case PrayerNotificationSound.twoNoteA:
        return 'snd_0_7_second_two_note_1_1757184381080';
      case PrayerNotificationSound.twoNoteB:
        return 'snd_0_7_second_two_note_2_1757184380970';
      case PrayerNotificationSound.softMix:
        return 'snd_1_second_soft_mix_of_3_1757184417575';
      case PrayerNotificationSound.warm8bitAlt:
        return 'snd_1_second_warm_8_bit_2_1757184359010';
      case PrayerNotificationSound.clearSound:
        return 'snd_4_second_clear_sound_3_1757184424196';
    }
  }

  /// iOS custom sound dosya adı (uzantı ile). system durumunda null.
  String? get iosFileName {
    switch (this) {
      case PrayerNotificationSound.system:
      case PrayerNotificationSound.systemAlarm:
      case PrayerNotificationSound.systemNotification:
      case PrayerNotificationSound.systemRingtone:
      case PrayerNotificationSound.ezan:
      case PrayerNotificationSound.ezanShort:
      case PrayerNotificationSound.ezanBeyoglu:
      case PrayerNotificationSound.ezanKalkan:
      case PrayerNotificationSound.ezanKalkanYatsi:
      case PrayerNotificationSound.ezanAsim:
      case PrayerNotificationSound.ezanKalkanSabah:
      case PrayerNotificationSound.ezanGocek:
      case PrayerNotificationSound.ezanGocek2:
      case PrayerNotificationSound.ezanMardin:
      case PrayerNotificationSound.ney:
      case PrayerNotificationSound.kanunMelody:
      case PrayerNotificationSound.ud:
      case PrayerNotificationSound.kalimba:
      case PrayerNotificationSound.bowl:
      case PrayerNotificationSound.glass:
      case PrayerNotificationSound.chimes:
      case PrayerNotificationSound.water:
      case PrayerNotificationSound.birds:
      case PrayerNotificationSound.drum:
      case PrayerNotificationSound.pixelTune:
      case PrayerNotificationSound.longNey:
        return null; // iOS cannot play Ogg, so it uses its own sound
      case PrayerNotificationSound.softBell:
        return '0.4_second_soft_8-bi-#2-1757184395518.wav';
      case PrayerNotificationSound.softBellAlt:
        return '0.4_second_soft_8-bi-#3-1757184395483.wav';
      case PrayerNotificationSound.shortAdhan:
        return '1_second_warm_8-bit_-1757184359004.wav';
      case PrayerNotificationSound.natureBell:
        return '0.5_second_cheerful_-#2-1757184376408.wav';
      case PrayerNotificationSound.gentleChime:
        return '0.6_second_airy_8-bi-#3-1757184382045.wav';
      case PrayerNotificationSound.qanun:
        return '0.5_second_qanun_str-#2-1757184432228.wav';
      case PrayerNotificationSound.single8:
        return '0.5_second_single_8--#3-1757184394621.wav';
      case PrayerNotificationSound.twoNoteA:
        return '0.7_second_two-note_-#1-1757184381080.wav';
      case PrayerNotificationSound.twoNoteB:
        return '0.7_second_two-note_-#2-1757184380970.wav';
      case PrayerNotificationSound.softMix:
        return '1_second_soft_mix_of-#3-1757184417575.wav';
      case PrayerNotificationSound.warm8bitAlt:
        return '1_second_warm_8-bit_-#2-1757184359010.wav';
      case PrayerNotificationSound.clearSound:
        return '4_second_clear_sound-#3-1757184424196.wav';
    }
  }

  /// Sistem seslerini sistem API'sı ile çalmak için gerekli URI
  UriAndroidNotificationSound? get systemSoundUri {
    switch (this) {
      case PrayerNotificationSound.systemAlarm:
        return UriAndroidNotificationSound(
          'content://settings/system/alarm_alert',
        );
      case PrayerNotificationSound.systemNotification:
        return UriAndroidNotificationSound(
          'content://settings/system/notification_sound',
        );
      case PrayerNotificationSound.systemRingtone:
        return UriAndroidNotificationSound(
          'content://settings/system/ringtone',
        );
      default:
        return null;
    }
  }
}

/// User choices that decide which alarms exist.
class NotificationPrefs {
  final bool paused;
  final bool onTime;
  final bool pre;
  final int preMinutes;
  final PrayerNotificationSound sound;

  /// { prayerName: { onTime, pre, preMinutes, sound, soundOnTime, soundPre } }
  final Map<String, Map<String, dynamic>> perPrayer;

  /// While set, alarms due within the next half hour are pushed back.
  final Duration? delaySoon;

  const NotificationPrefs({
    this.paused = false,
    this.onTime = true,
    this.pre = false,
    this.preMinutes = 10,
    this.sound = PrayerNotificationSound.system,
    this.perPrayer = const {},
    this.delaySoon,
  });
}

/// One alarm to hand to the OS. Pure data so planning can be unit-tested.
class PlannedNotification {
  final int id;
  final PrayerTime prayer;
  final DateTime at;

  /// Null for the on-time alert, otherwise minutes before the prayer.
  final int? minutesBefore;
  final PrayerNotificationSound sound;

  const PlannedNotification({
    required this.id,
    required this.prayer,
    required this.at,
    required this.minutesBefore,
    required this.sound,
  });
}

class PrayerNotificationService {
  static const _firstId = 1000;
  static const _lastId = 1999;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  static bool _tzReady = false;

  /// Serialises schedule calls so quick setting changes cannot interleave.
  Future<void> _queue = Future.value();
  int _generation = 0;

  static PrayerNotificationSound? _sound(Object? id) {
    for (final s in PrayerNotificationSound.values) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// A call to prayer may only announce that a prayer has begun: never a
  /// reminder beforehand, nor sunrise.
  static PrayerNotificationSound _notEzan(PrayerNotificationSound s) =>
      s.isEzan ? PrayerNotificationSound.system : s;

  static List<PlannedNotification> plan(
    List<DailyPrayerTimes> days,
    NotificationPrefs prefs,
    DateTime now, {
    int limit = 120,
  }) {
    if (prefs.paused) return const [];
    final out = <PlannedNotification>[];
    DateTime shift(DateTime t) {
      final delay = prefs.delaySoon;
      if (delay == null || t.difference(now).inMinutes > 30) return t;
      return t.add(delay);
    }

    for (var d = 0; d < days.length; d++) {
      for (var i = 0; i < days[d].times.length; i++) {
        final p = days[d].times[i];
        if (!p.time.isAfter(now)) continue;
        final o = prefs.perPrayer[p.name];
        final id = _firstId + d * 40 + i * 2;
        if (o?['onTime'] as bool? ?? prefs.onTime) {
          out.add(
            PlannedNotification(
              id: id,
              prayer: p,
              at: shift(p.time),
              minutesBefore: null,
              sound:
                  _sound(o?['soundOnTime'] ?? o?['sound']) ??
                  (PrayerNames.fard.contains(p.name)
                      ? prefs.sound
                      : _notEzan(prefs.sound)),
            ),
          );
        }
        if (o?['pre'] as bool? ?? prefs.pre) {
          final minutes = o?['preMinutes'] as int? ?? prefs.preMinutes;
          final at = p.time.subtract(Duration(minutes: minutes));
          if (at.isAfter(now)) {
            out.add(
              PlannedNotification(
                id: id + 1,
                prayer: p,
                at: shift(at),
                minutesBefore: minutes,
                sound: _notEzan(
                  _sound(o?['soundPre'] ?? o?['sound']) ?? prefs.sound,
                ),
              ),
            );
          }
        }
      }
    }
    out.sort((a, b) => a.at.compareTo(b.at));
    return out.length > limit ? out.sublist(0, limit) : out;
  }

  Future<void> init() async {
    if (_initialized) return;
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_mosque'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
        linux: LinuxInitializationSettings(defaultActionName: 'Prayly'),
        windows: WindowsInitializationSettings(
          appName: 'Prayly',
          appUserModelId: 'com.prayly.app',
          guid: '3f2504e0-4f89-11d3-9a0c-0305e82c3301',
        ),
      ),
    );
    if (!_tzReady) {
      tzdata.initializeTimeZones();
      // Alarms are absolute instants, so UTC is always a correct local zone.
      tz.setLocalLocation(tz.UTC);
      _tzReady = true;
    }
    _initialized = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> requestPermission() async {
    try {
      await init();
      await _android?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  /// Replaces every pending prayer alarm with a fresh plan for [days].
  Future<void> sync(
    List<DailyPrayerTimes> days,
    NotificationPrefs prefs,
    AppLocalizations l10n,
  ) {
    if (kIsWeb) return Future.value();
    final generation = ++_generation;
    return _queue = _queue.then((_) async {
      if (generation != _generation) return; // superseded while waiting
      try {
        await _apply(days, prefs, l10n, generation);
      } catch (e) {
        debugPrint('Scheduling notifications failed: $e');
      }
    });
  }

  Future<void> _apply(
    List<DailyPrayerTimes> days,
    NotificationPrefs prefs,
    AppLocalizations l10n,
    int generation,
  ) async {
    await init();
    for (final p in await _plugin.pendingNotificationRequests()) {
      // 100 is the single alarm that older versions used.
      if (p.id == 100 || (p.id >= _firstId && p.id <= _lastId)) {
        await _plugin.cancel(p.id);
      }
    }
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    // iOS keeps only the 64 soonest local notifications.
    final planned = plan(
      days,
      prefs,
      DateTime.now(),
      limit: defaultTargetPlatform == TargetPlatform.iOS ? 60 : 120,
    );
    for (final n in planned) {
      if (generation != _generation) return;
      final name = localizedPrayer(l10n, n.prayer.name);
      final before = n.minutesBefore;
      await _plugin.zonedSchedule(
        n.id,
        before == null
            ? l10n.notificationTitleOnTime(name)
            : l10n.notificationTitlePre(name),
        before == null
            ? l10n.notificationBodyOnTime(n.prayer.clock)
            : l10n.notificationBodyPre(before),
        tz.TZDateTime.from(n.at, tz.UTC),
        _details(n.sound),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  NotificationDetails _details(PrayerNotificationSound sound) {
    final raw = sound.androidRawName;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'prayer_times_${sound.id}',
        'Prayer Times',
        channelDescription: 'Prayer time alerts',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
        sound: raw != null
            ? RawResourceAndroidNotificationSound(raw)
            : sound.systemSoundUri,
      ),
      iOS: DarwinNotificationDetails(sound: sound.iosFileName),
      windows: const WindowsNotificationDetails(),
    );
  }
}
