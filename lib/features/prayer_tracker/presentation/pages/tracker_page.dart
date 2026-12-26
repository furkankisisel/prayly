import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../app/home_shell.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/l10n_ext.dart';
import '../../../../shared/ui.dart';
import '../../../prayer_times/domain/entities/prayer_time.dart';
import '../../../prayer_times/domain/islamic_calendar.dart';
import '../../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../data/prayer_tracker_storage.dart';
import '../controllers/tracker_controller.dart';
import '../widgets/log_sheet.dart';
import 'qada_page.dart';

class TrackerPage extends StatefulWidget {
  const TrackerPage({super.key});

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  late DateTime _day;
  late DateTime _month;
  DateTime? _handled;

  @override
  void initState() {
    super.initState();
    _select(context.read<TrackerController>().today);
  }

  void _select(DateTime d) {
    _day = d;
    _month = DateTime(d.year, d.month);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tracker = context.watch<TrackerController>();
    final requested = context.watch<HomeTab>().trackerDay;
    if (requested != _handled) {
      _handled = requested;
      if (requested != null) _select(requested);
    }
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(l10n.navigationTracker, style: text.headlineSmall),
          const SizedBox(height: 12),
          _MonthCard(
            month: _month,
            selected: _day,
            tracker: tracker,
            onSelect: (d) => setState(() => _select(d)),
            onMonth: (m) => setState(() => _month = m),
          ),
          SectionTitle(
            _day == tracker.today
                ? l10n.trackerToday
                : DateFormat('d MMMM EEEE', l10n.localeName).format(_day),
          ),
          _DayCard(day: _day, tracker: tracker),
          SectionTitle(l10n.qadaTitle),
          AppCard(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const QadaPage())),
            child: Row(
              children: [
                const Icon(Icons.history),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tracker.totalOwed == 0
                            ? l10n.qadaNone
                            : l10n.qadaOwed(tracker.totalOwed),
                        style: text.titleMedium,
                      ),
                      Text(
                        l10n.qadaCardHint,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          SectionTitle(l10n.last30Days),
          _Stats(tracker: tracker),
        ],
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final TrackerController tracker;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<DateTime> onMonth;
  const _MonthCard({
    required this.month,
    required this.selected,
    required this.tracker,
    required this.onSelect,
    required this.onMonth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final today = tracker.today;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final lead = month.weekday - 1; // weeks start on Monday
    final isThisMonth = month.year == today.year && month.month == today.month;
    final wd = DateFormat('EEEEE', l10n.localeName);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: l10n.previousMonth,
                onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  DateFormat('MMMM yyyy', l10n.localeName).format(month),
                  textAlign: TextAlign.center,
                  style: text.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.nextMonth,
                onPressed: isThisMonth
                    ? null
                    : () => onMonth(DateTime(month.year, month.month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    wd.format(DateTime(2024, 1, 1 + i)),
                    textAlign: TextAlign.center,
                    style: text.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (var d = 1; d <= days; d++)
                _DayCell(
                  day: DateTime(month.year, month.month, d),
                  selected: selected,
                  tracker: tracker,
                  onTap: onSelect,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final DateTime selected;
  final TrackerController tracker;
  final ValueChanged<DateTime> onTap;
  const _DayCell({
    required this.day,
    required this.selected,
    required this.tracker,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final colors = PrayerColors.of(context);
    final future = day.isAfter(tracker.today);
    final excused = tracker.isExcused(day);
    final isSelected = day == selected;
    return Semantics(
      button: !future,
      selected: isSelected,
      label:
          '${DateFormat('d MMMM', l10n.localeName).format(day)}, '
          '${excused ? l10n.excusedDay : '${tracker.loggedOn(day)}/5'}',
      excludeSemantics: true,
      child: InkWell(
        onTap: future ? null : () => onTap(day),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 2,
              color: isSelected ? scheme.secondary : Colors.transparent,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Text(
                  '${day.day}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: future
                        ? scheme.onSurfaceVariant.withValues(alpha: .5)
                        : scheme.onSurface,
                    fontWeight: day == tracker.today ? FontWeight.w800 : null,
                  ),
                ),
                const SizedBox(height: 4),
                // One pixel per prayer, in the colour of its status.
                Row(
                  children: [
                    for (final p in PrayerNames.fard)
                      Container(
                        width: 5,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: .75),
                        color: future
                            ? Colors.transparent
                            : excused
                            ? scheme.primary.withValues(alpha: .35)
                            : switch (tracker.statusOf(day, p)) {
                                PrayerStatus.none => colors.empty,
                                final s => statusLook(context, s).color,
                              },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final DateTime day;
  final TrackerController tracker;
  const _DayCard({required this.day, required this.tracker});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final times = context.watch<PrayerTimesController>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isToday = day == tracker.today;
    final excused = tracker.isExcused(day);

    Widget row(String name) {
      final start = isToday ? times.today.byName(name)?.time : null;
      final open = start == null || !start.isAfter(DateTime.now());
      final record = tracker.recordsOn(day)[name];
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(localizedPrayer(l10n, name), style: text.titleMedium),
                    if (record?.location case final m?)
                      Text(
                        m.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (open)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: StatusPill(
                        status: record?.status ?? PrayerStatus.none,
                        onTap: () => showLogSheet(context, day, name),
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(
                      l10n.notYet,
                      textAlign: TextAlign.end,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (!excused)
            for (final p in IslamicCalendar.prayersFor(day)) ...[
              row(p),
              const Divider(),
            ],
          SwitchListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
            title: Text(l10n.excusedDay, style: text.titleMedium),
            subtitle: Text(l10n.excusedHint),
            value: excused,
            onChanged: (_) => tracker.toggleExcused(day),
          ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  final TrackerController tracker;
  const _Stats({required this.tracker});

  static const _order = [
    PrayerStatus.cemaat,
    PrayerStatus.kilindi,
    PrayerStatus.kaza,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final t = tracker.today;
    final days = [
      for (var i = 0; i < 30; i++)
        if (!tracker.isExcused(DateTime(t.year, t.month, t.day - i)))
          DateTime(t.year, t.month, t.day - i),
    ];
    int count(String p, PrayerStatus s) =>
        days.where((d) => tracker.statusOf(d, p) == s).length;
    int logged(String p) => _order.fold(0, (a, s) => a + count(p, s));
    final ranked = [...PrayerNames.fard]
      ..sort((a, b) => logged(a).compareTo(logged(b)));
    // Only worth saying when one prayer clearly lags behind the others.
    final gap = logged(ranked.last) - logged(ranked.first) >= 3;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in PrayerNames.fard)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 74,
                    child: Text(
                      localizedPrayer(l10n, p),
                      style: text.bodyMedium,
                    ),
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 14,
                      child: Row(
                        children: [
                          for (final s in _order)
                            if (count(p, s) > 0)
                              Expanded(
                                flex: count(p, s),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 2),
                                  color: statusLook(context, s).color,
                                ),
                              ),
                          if (days.length > logged(p))
                            Expanded(
                              flex: days.length - logged(p),
                              child: ColoredBox(
                                color: PrayerColors.of(context).empty,
                                child: const SizedBox.expand(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 52,
                    child: Text(
                      '${logged(p)}/${days.length}',
                      textAlign: TextAlign.right,
                      style: text.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final s in _order)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      color: statusLook(context, s).color,
                    ),
                    const SizedBox(width: 6),
                    Text(statusLook(context, s).label, style: text.bodySmall),
                  ],
                ),
            ],
          ),
          if (gap) ...[
            const SizedBox(height: 14),
            Text(
              l10n.weakestPrayer(localizedPrayer(l10n, ranked.first)),
              style: text.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
