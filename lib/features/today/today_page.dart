import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../app/home_shell.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/pixel_number.dart';
import '../../shared/pixel_art.dart';
import '../../shared/sky/pixel_sky.dart';
import '../../shared/sky/scene_page.dart';
import '../../shared/sky/sky_phase.dart';
import '../../shared/ui.dart';
import '../prayer_times/domain/entities/prayer_time.dart';
import '../prayer_times/domain/islamic_calendar.dart';
import '../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../prayer_tracker/data/prayer_tracker_storage.dart';
import '../prayer_tracker/presentation/controllers/tracker_controller.dart';
import '../prayer_tracker/presentation/widgets/log_sheet.dart';
import '../settings/settings_page.dart';
import 'month_page.dart';
import 'place_sheet.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final times = context.watch<PrayerTimesController>();
    final tracker = context.watch<TrackerController>();
    final l10n = context.l10n;
    final phase = SkyPhase.of(times.current.name);

    return ScenePage(
      phase: phase,
      children: [
        _Hero(times: times, tracker: tracker, phase: phase),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._notices(context, times, tracker),
              _PrayerList(times: times, tracker: tracker),
              const SizedBox(height: 12),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const MonthPage()),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.monthTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _notices(
    BuildContext context,
    PrayerTimesController times,
    TrackerController tracker,
  ) {
    final l10n = context.l10n;
    final out = <Widget>[];

    final problem = times.locationProblem;
    if (problem != null) {
      final blocked = problem == LocationProblem.deniedForever;
      final off = problem == LocationProblem.serviceOff;
      out.add(
        Notice(
          icon: Icons.location_off_outlined,
          text: l10n.noticeLocation(times.place.city ?? l10n.currentLocation),
          actionLabel: blocked || off ? l10n.openSettings : l10n.retry,
          onAction: () async {
            if (off) {
              await Geolocator.openLocationSettings();
            } else if (blocked) {
              await Geolocator.openAppSettings();
            } else {
              await times.useDeviceLocation();
            }
          },
        ),
      );
    }

    final night = times.holyNight;
    if (night != null) {
      out.add(
        Notice(
          icon: Icons.nights_stay_outlined,
          text: l10n.noticeHolyNight(localizedHolyNight(l10n, night)),
          warm: true,
        ),
      );
    }

    final k = times.kerahat;
    if (k != null) {
      final until = TimeOfDay.fromDateTime(k.$2).format(context);
      out.add(
        Notice(
          icon: Icons.hourglass_bottom,
          text: switch (k.$1) {
            KerahatKind.sunrise => l10n.kerahatSunrise(until),
            KerahatKind.zenith => l10n.kerahatZenith(until),
            KerahatKind.sunset => l10n.kerahatSunset(until),
          },
        ),
      );
    }

    final t = tracker.today;
    final yesterday = DateTime(t.year, t.month, t.day - 1);
    final missing = PrayerNames.fard.length - tracker.loggedOn(yesterday);
    // Only nudge people who were tracking already.
    final tracksRegularly = tracker.log.keys.any(
      (d) => d.isBefore(t) && tracker.loggedOn(d) > 0,
    );
    if (tracksRegularly && missing > 0 && !tracker.isExcused(yesterday)) {
      out.add(
        Notice(
          icon: Icons.edit_calendar_outlined,
          text: l10n.noticeYesterday(missing),
          actionLabel: l10n.complete,
          onAction: () =>
              context.read<HomeTab>().go(AppTab.tracker, day: yesterday),
        ),
      );
    }
    return [
      for (final n in out)
        Padding(padding: const EdgeInsets.only(bottom: 12), child: n),
    ];
  }
}

class _Hero extends StatelessWidget {
  final PrayerTimesController times;
  final TrackerController tracker;
  final SkyPhase phase;
  const _Hero({
    required this.times,
    required this.tracker,
    required this.phase,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ink = phase.ink;
    final text = Theme.of(context).textTheme;
    final next = times.next;
    final sky = celestialAt(times.today, DateTime.now());
    final place = times.locating
        ? l10n.locating
        : times.place.city ?? l10n.currentLocation;

    return PixelSky(
      phase: phase,
      celestial: sky.t,
      moon: sky.moon,
      stage: tracker.game.stage,
      lit: [
        for (final p in PrayerNames.fard)
          tracker.statusOf(tracker.today, p) != PrayerStatus.none,
      ],
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => showPlaceSheet(context),
                        style: TextButton.styleFrom(
                          foregroundColor: ink,
                          minimumSize: const Size(48, 48),
                        ),
                        icon: Icon(
                          times.place.isGps
                              ? Icons.near_me_outlined
                              : Icons.place_outlined,
                          size: 20,
                        ),
                        label: Text(
                          place,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium?.copyWith(color: ink),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.settingsTitle,
                    color: ink,
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SettingsPage(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.timeUntil(localizedPrayer(l10n, next.name)),
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: ink),
            ),
            const SizedBox(height: 12),
            Center(
              child: ValueListenableBuilder(
                valueListenable: times.remaining,
                builder: (_, left, _) => PixelNumber(
                  PrayerTimesController.formatCountdown(left),
                  color: ink,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              IslamicCalendar.label(times.todayDate, l10n.localeName),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: ink),
            ),
            // Room for the mosque: its highest part is 42 of 96 columns tall.
            SizedBox(height: MediaQuery.sizeOf(context).width * .52),
          ],
        ),
      ),
    );
  }
}

class _PrayerList extends StatelessWidget {
  final PrayerTimesController times;
  final TrackerController tracker;
  const _PrayerList({required this.times, required this.tracker});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final day = tracker.today;
    final now = DateTime.now();
    final nextName = times.next.name;
    final extras = IslamicCalendar.extraPrayers(day);
    final logged = tracker.loggedOn(day);
    // With enlarged text the status no longer fits beside the time.
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 12.5;

    Widget row(String name, {PrayerTime? time, bool loggable = true}) {
      final started = time == null || !time.time.isAfter(now);
      final isNext =
          time != null &&
          name == nextName &&
          times.next.time.isAtSameMomentAs(time.time);
      final muted = started && !loggable;
      final fg = muted ? scheme.onSurfaceVariant : scheme.onSurface;
      final pill = loggable && started
          ? StatusPill(
              status: tracker.statusOf(day, name),
              onTap: () => showLogSheet(context, day, name),
            )
          : null;
      final line = Container(
        color: isNext ? scheme.secondaryContainer : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            Expanded(
              child: Text(
                localizedPrayer(l10n, name),
                style: text.titleMedium?.copyWith(
                  color: isNext ? scheme.onSecondaryContainer : fg,
                ),
              ),
            ),
            if (time != null)
              Text(
                time.clock,
                style: AppTheme.figures(
                  size: 19,
                  color: isNext ? scheme.onSecondaryContainer : fg,
                ),
              ),
            if (!bigText)
              SizedBox(
                width: 128,
                child: Align(alignment: Alignment.centerRight, child: pill),
              ),
          ],
        ),
      );
      if (!bigText || pill == null) return line;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          line,
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: pill,
          ),
        ],
      );
    }

    final rows = <Widget>[
      for (final t in times.today.times) ...[
        row(t.name, time: t, loggable: PrayerNames.fard.contains(t.name)),
        if (t.name == PrayerNames.gunes && extras.contains(PrayerNames.bayram))
          row(PrayerNames.bayram),
        if (t.name == PrayerNames.yatsi && extras.contains(PrayerNames.teravih))
          row(PrayerNames.teravih),
      ],
    ];

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: PixelBar(value: logged / 5, segments: 5, height: 12),
                ),
                const SizedBox(width: 12),
                Text('$logged/5', style: AppTheme.figures(size: 17)),
                if (tracker.game.streak > 0) ...[
                  const SizedBox(width: 14),
                  const PixelIcon(Sprite.flame),
                  const SizedBox(width: 4),
                  Text(
                    l10n.daysCount(tracker.game.streak),
                    style: text.labelLarge,
                  ),
                ],
              ],
            ),
          ),
          for (final r in rows) ...[const Divider(), r],
        ],
      ),
    );
  }
}
