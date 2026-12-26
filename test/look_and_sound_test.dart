import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayly/core/theme/app_controller.dart';
import 'package:prayly/core/theme/app_palette.dart';
import 'package:prayly/features/prayer_times/data/services/notification_service.dart';
import 'package:prayly/features/prayer_times/domain/entities/daily_prayer_times.dart';
import 'package:prayly/features/prayer_times/domain/entities/prayer_time.dart';
import 'package:prayly/features/settings/backup.dart';
import 'package:prayly/shared/pixel_art.dart';
import 'package:prayly/shared/sky/scene_colors.dart';
import 'package:prayly/shared/sky/sky_phase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every palette must keep its text readable; fills need 3:1 (WCAG 1.4.11).
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + .05) / (math.min(x, y) + .05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final p in AppPalette.values) {
    test('text stays readable in ${p.name}', () {
      for (final t in [p.light, p.dark]) {
        for (final (what, fg, bg) in [
          ('ink on page', t.ink, t.page),
          ('soft ink on page', t.inkSoft, t.page),
          ('soft ink on card', t.inkSoft, t.card),
          ('primary on page', t.primary, t.page),
          ('primary on card', t.primary, t.card),
          ('accent on card', t.accent, t.card),
          ('on primary', t.onPrimary, t.primary),
          ('on accent', t.onAccent, t.accent),
          ('on soft accent', t.onAccentSoft, t.accentSoft),
        ]) {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: what);
        }
      }
      for (final phase in SkyPhase.values) {
        final sky = SceneColors.of(phase, p).sky;
        for (final c in sky.take(2)) {
          expect(
            contrast(phase.ink, c),
            greaterThanOrEqualTo(4.5),
            reason: 'ink on the ${phase.name} sky',
          );
        }
      }
    });
  }

  test('the palette is remembered and handed to the widgets', () async {
    SharedPreferences.setMockInitialValues({});
    await (await AppController.create()).setPalette(AppPalette.zumrut);
    expect((await AppController.create()).palette, AppPalette.zumrut);
    final prefs = await SharedPreferences.getInstance();
    final scene = jsonDecode(prefs.getString('widget_scene_v1')!) as Map;
    expect(scene.keys, SkyPhase.values.map((p) => p.name));
    expect(scene.values.every((c) => (c as List).length == 6), isTrue);
  });

  test('every melody exists in the app and in the Android resources', () {
    final files = [for (final s in PrayerNotificationSound.values) ?s.file];
    expect(files, hasLength(22));
    for (final f in files) {
      for (final dir in ['assets/sounds', 'android/app/src/main/res/raw']) {
        expect(File('$dir/$f.ogg').lengthSync(), greaterThan(5000), reason: f);
      }
    }
  });

  test('a call to prayer only announces that a prayer has begun', () {
    final day = DateTime(2026, 6, 1);
    final times = DailyPrayerTimes(
      date: day,
      times: [
        for (final (i, n) in [
          PrayerNames.imsak,
          PrayerNames.sabah,
          PrayerNames.gunes,
          PrayerNames.ogle,
        ].indexed)
          PrayerTime(n, day.add(Duration(hours: 4 + i))),
      ],
    );
    final planned = PrayerNotificationService.plan(
      [times],
      const NotificationPrefs(pre: true, sound: PrayerNotificationSound.ezan),
      day,
    );
    expect(planned, hasLength(8));
    for (final n in planned) {
      final begins =
          n.minutesBefore == null && PrayerNames.fard.contains(n.prayer.name);
      expect(n.sound.isEzan, begins, reason: n.prayer.name);
    }
  });

  test('a backup brings back every kind of setting but no sign-in', () async {
    SharedPreferences.setMockInitialValues({
      'a': true,
      'b': 3,
      'c': 41.0,
      'd': 'x',
      'e': ['p', 'q'],
      'companion_session_v1': 'secret',
    });
    final prefs = await SharedPreferences.getInstance();
    final text = Backup.encode(prefs);
    expect(text, isNot(contains('secret')));
    await prefs.clear();
    expect(await Backup.restore(prefs, '{"app":"other"}'), isFalse);
    expect(await Backup.restore(prefs, 'not json'), isFalse);
    expect(prefs.getKeys(), isEmpty);
    expect(await Backup.restore(prefs, text), isTrue);
    expect(prefs.getBool('a'), isTrue);
    expect(prefs.getInt('b'), 3);
    expect(prefs.getDouble('c'), 41.0);
    expect(prefs.getString('d'), 'x');
    expect(prefs.getStringList('e'), ['p', 'q']);
    expect(prefs.getKeys(), hasLength(5));
  });

  test('sprites are 12 by 12', () {
    for (final s in Sprite.values) {
      final rows = s.rows.split('\n');
      expect(rows, hasLength(12), reason: s.name);
      expect(rows.every((r) => r.length == 12), isTrue, reason: s.name);
    }
  });
}
