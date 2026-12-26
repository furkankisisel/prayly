import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/l10n_ext.dart';
import '../../companion/presentation/plan_sheet.dart';
import '../../prayer_times/domain/entities/prayer_time.dart';
import '../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../prayer_tracker/data/prayer_tracker_storage.dart';
import '../../prayer_tracker/presentation/controllers/tracker_controller.dart';
import '../../prayer_tracker/presentation/widgets/log_sheet.dart';
import '../../prayer_tracker/presentation/widgets/mosque_picker.dart';
import '../domain/mosque.dart';
import 'mosques_page.dart';

Future<void> showMosqueSheet(BuildContext context, Mosque m) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => _MosqueSheet(mosque: m, page: context),
    );

class _MosqueSheet extends StatelessWidget {
  final Mosque mosque;

  /// Context of the page below, which outlives this sheet.
  final BuildContext page;
  const _MosqueSheet({required this.mosque, required this.page});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final times = context.watch<PrayerTimesController>();
    final tracker = context.watch<TrackerController>();
    final here = mosque.toLocation(l10n.unnamedMosque);
    final visits = [
      for (final day in tracker.log.values)
        for (final r in day.values)
          if (r.location?.uniqueId == here.uniqueId &&
              r.status != PrayerStatus.none)
            r,
    ].length;
    // The prayer that can be logged right now: the latest one that started.
    final current = PrayerNames.fard.contains(times.current.name)
        ? times.current.name
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(here.name, style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            [?mosque.area, formatDistance(mosque.distance)].join(' · '),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Text(reachText(context, mosque, times), style: text.bodyLarge),
          if (visits > 0) ...[
            const SizedBox(height: 4),
            Text(l10n.prayedHere(visits), style: text.bodyLarge),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => openExternal(context, mosque.directions),
            icon: const Icon(Icons.directions_walk),
            label: Text(l10n.directions),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              showPlanSheet(page, mosque);
            },
            icon: const Icon(Icons.group_add_outlined),
            label: Text(l10n.goTogether),
          ),
          if (current != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                showLogSheet(page, tracker.today, current, at: here);
              },
              icon: const Icon(Icons.check),
              label: Text(
                l10n.loggedHere(localizedPrayer(l10n, current)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
