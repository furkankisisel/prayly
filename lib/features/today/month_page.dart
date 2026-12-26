import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../shared/l10n_ext.dart';
import '../prayer_times/domain/entities/prayer_time.dart';
import '../prayer_times/domain/islamic_calendar.dart';
import '../prayer_times/presentation/controllers/prayer_times_controller.dart';

/// Imsakiye: thirty days of times, calculated on the device.
class MonthPage extends StatelessWidget {
  const MonthPage({super.key});

  static const _columns = [
    PrayerNames.imsak,
    PrayerNames.gunes,
    PrayerNames.ogle,
    PrayerNames.ikindi,
    PrayerNames.aksam,
    PrayerNames.yatsi,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final times = context.watch<PrayerTimesController>();
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final start = times.todayDate;
    final fmt = DateFormat('d MMM', l10n.localeName);
    final wd = DateFormat('EEE', l10n.localeName);
    final cell = text.bodySmall!.copyWith(
      color: scheme.onSurface,
      fontSize: 13,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget line(String lead, String sub, List<String> cells, {bool head = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            children: [
              SizedBox(
                width: 62,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lead, style: cell.copyWith(fontWeight: FontWeight.w700)),
                    if (sub.isNotEmpty)
                      Text(
                        sub,
                        style: text.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              for (final c in cells)
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      c,
                      style: head
                          ? text.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            )
                          : cell,
                    ),
                  ),
                ),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.monthTitle)),
      body: Column(
        children: [
          line('', '', [
            for (final c in _columns) localizedPrayer(l10n, c),
          ], head: true),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: 30,
              itemBuilder: (context, i) {
                final d = DateTime(start.year, start.month, start.day + i);
                final day = times.dayFor(d);
                final night = IslamicCalendar.nightOf(d);
                final eid = IslamicCalendar.extraPrayers(
                  d,
                ).contains(PrayerNames.bayram);
                final note = eid
                    ? l10n.prayerEid
                    : night == null
                    ? null
                    : localizedHolyNight(l10n, night);
                return Container(
                  color: i == 0
                      ? scheme.secondaryContainer.withValues(alpha: .6)
                      : d.weekday == DateTime.friday
                      ? scheme.surfaceContainerHigh
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      line(fmt.format(d), wd.format(d), [
                        for (final c in _columns) day.byName(c)!.clock,
                      ]),
                      if (note != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                          child: Text(
                            note,
                            style: text.labelMedium?.copyWith(
                              color: scheme.secondary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
