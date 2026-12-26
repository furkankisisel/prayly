import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../shared/l10n_ext.dart';
import '../../../../shared/ui.dart';
import '../../../mosques/presentation/mosques_controller.dart';
import '../../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../data/prayer_tracker_storage.dart';
import '../controllers/tracker_controller.dart';
import 'celebrate.dart';
import 'mosque_picker.dart';

/// The single place where a prayer is recorded, from every screen.
Future<void> showLogSheet(
  BuildContext context,
  DateTime day,
  String prayer, {
  PrayerLocation? at,
}) async {
  final outcome = await showModalBottomSheet<LogOutcome>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _LogSheet(day: day, prayer: prayer, at: at),
  );
  if (outcome != null && context.mounted) await celebrate(context, outcome);
}

class _LogSheet extends StatefulWidget {
  final DateTime day;
  final String prayer;
  final PrayerLocation? at;
  const _LogSheet({required this.day, required this.prayer, this.at});

  @override
  State<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends State<_LogSheet> {
  PrayerRecord? _existing;
  PrayerLocation? _where;

  @override
  void initState() {
    super.initState();
    _existing = context.read<TrackerController>().recordsOn(
      widget.day,
    )[widget.prayer];
    _where = widget.at ?? _existing?.location;
  }

  Future<void> _save(PrayerStatus s) async {
    HapticFeedback.mediumImpact();
    final navigator = Navigator.of(context);
    final outcome = await context.read<TrackerController>().setRecord(
      widget.day,
      widget.prayer,
      s,
      location: s == PrayerStatus.none ? null : _where,
    );
    if (mounted) navigator.pop(outcome);
  }

  /// Mosques worth offering in one tap: the chosen one, the one the user is
  /// standing next to, and the last one used.
  List<PrayerLocation> _quickMosques() {
    final l10n = context.l10n;
    final place = context.read<PrayerTimesController>().place;
    final near = context.read<MosquesController>().mosques.firstOrNull;
    final last = context.read<TrackerController>().lastMosque;
    final seen = <String>{};
    return [
      for (final m in [
        ?_where,
        if (near != null && place.isGps && near.distance < 250)
          near.toLocation(l10n.unnamedMosque),
        ?last,
      ])
        if (seen.add(m.uniqueId)) m,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final date = DateFormat('d MMMM EEEE', l10n.localeName).format(widget.day);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(localizedPrayer(l10n, widget.prayer), style: text.headlineSmall),
          const SizedBox(height: 2),
          Text(
            date,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 20),
          Text(l10n.whereQuestion, style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoiceChip(
                label: Text(l10n.notAtMosque),
                selected: _where == null,
                onSelected: (_) => setState(() => _where = null),
              ),
              for (final m in _quickMosques())
                ChoiceChip(
                  avatar: const Icon(Icons.mosque_outlined, size: 18),
                  label: Text(m.name),
                  selected: _where?.uniqueId == m.uniqueId,
                  onSelected: (_) => setState(() => _where = m),
                ),
              ActionChip(
                avatar: const Icon(Icons.search, size: 18),
                label: Text(l10n.otherMosque),
                onPressed: () async {
                  final m = await showMosquePicker(context);
                  if (m != null && mounted) setState(() => _where = m);
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.howQuestion, style: text.titleMedium),
          const SizedBox(height: 8),
          for (final s in const [
            PrayerStatus.kilindi,
            PrayerStatus.cemaat,
            PrayerStatus.kaza,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _StatusButton(
                status: s,
                selected: _existing?.status == s,
                onTap: () => _save(s),
              ),
            ),
          if (_existing != null)
            TextButton.icon(
              onPressed: () => _save(PrayerStatus.none),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.deleteRecord),
              style: TextButton.styleFrom(
                foregroundColor: scheme.error,
                minimumSize: const Size(48, 48),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final PrayerStatus status;
  final bool selected;
  final VoidCallback onTap;
  const _StatusButton({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final look = statusLook(context, status);
    return Semantics(
      selected: selected,
      child: AppCard(
        color: look.color.withValues(alpha: selected ? .26 : .12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            Icon(look.icon, color: look.color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    look.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    switch (status) {
                      PrayerStatus.cemaat => l10n.congregationHint,
                      PrayerStatus.kaza => l10n.makeupHint,
                      _ => l10n.prayedHint,
                    },
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: look.color),
          ],
        ),
      ),
    );
  }
}
