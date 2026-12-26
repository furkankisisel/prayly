import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../shared/l10n_ext.dart';
import '../../../shared/ui.dart';
import '../../mosques/domain/mosque.dart';
import '../../prayer_times/domain/entities/prayer_time.dart';
import '../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../data/companion_api.dart';
import '../domain/companion_models.dart';
import 'companion_controller.dart';
import 'companion_labels.dart';
import 'companion_section.dart';

/// "Let's go together": invite friends by message, or (when the community
/// server is set up) open the plan to people who go to the same mosque.
Future<void> showPlanSheet(BuildContext context, Mosque mosque) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _PlanSheet(mosque: mosque, page: context),
    );

class _PlanSheet extends StatefulWidget {
  final Mosque mosque;
  final BuildContext page;
  const _PlanSheet({required this.mosque, required this.page});

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  late final List<PrayerTime> _options;
  late PrayerTime _prayer;
  int _before = 15;
  MeetSpot _spot = MeetSpot.gate;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final times = context.read<PrayerTimesController>();
    final now = DateTime.now();
    _options = [...times.today.times, ...times.tomorrow.times]
        .where(
          (t) =>
              PrayerNames.fard.contains(t.name) &&
              t.time.isAfter(now.add(const Duration(minutes: 10))),
        )
        .take(5)
        .toList();
    _prayer = _options.first;
  }

  DateTime get _meetAt => _prayer.time.subtract(Duration(minutes: _before));

  String _clock(DateTime t) => TimeOfDay.fromDateTime(t).format(context);

  bool get _tomorrow => _meetAt.day != DateTime.now().day;

  Future<void> _share() async {
    final l10n = context.l10n;
    final m = widget.mosque;
    final text = l10n.inviteText(
      _tomorrow ? l10n.tomorrow : l10n.trackerToday,
      localizedPrayer(l10n, _prayer.name),
      m.name ?? l10n.unnamedMosque,
      _clock(_meetAt),
      spotLabel(l10n, _spot),
      m.mapLink.toString(),
    );
    await SharePlus.instance.share(ShareParams(text: text));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _publish() async {
    final l10n = context.l10n;
    final companion = context.read<CompanionController>();
    final place = context.read<PrayerTimesController>().place;
    if (companion.profile == null) {
      if (!await showCompanionJoin(context) || !mounted) return;
    }
    setState(() => _busy = true);
    try {
      await companion.create(
        place,
        mosque: widget.mosque,
        mosqueName: widget.mosque.name ?? l10n.unnamedMosque,
        prayer: _prayer.name,
        meetAt: _meetAt,
        spot: _spot,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      if (widget.page.mounted) showMessage(widget.page, l10n.planPublished);
    } on CompanionException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      Navigator.of(context).pop();
      if (widget.page.mounted) {
        showMessage(widget.page, companionError(l10n, e.code));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final configured = context.watch<CompanionController>().configured;
    final tooSoon = !_meetAt.isAfter(DateTime.now());

    Widget group(String title, List<Widget> chips) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.titleMedium),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: chips),
        const SizedBox(height: 18),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.goTogether, style: text.headlineSmall),
          const SizedBox(height: 2),
          Text(widget.mosque.name ?? l10n.unnamedMosque, style: text.bodyLarge),
          const SizedBox(height: 18),
          group(l10n.planWhichPrayer, [
            for (final p in _options)
              ChoiceChip(
                label: Text('${localizedPrayer(l10n, p.name)} ${p.clock}'),
                selected: identical(p, _prayer),
                onSelected: (_) => setState(() => _prayer = p),
              ),
          ]),
          group(l10n.planHowEarly, [
            for (final m in const [5, 10, 15, 30])
              ChoiceChip(
                label: Text(l10n.minutesBefore(m)),
                selected: m == _before,
                onSelected: (_) => setState(() => _before = m),
              ),
          ]),
          group(l10n.planWhere, [
            for (final s in MeetSpot.values)
              ChoiceChip(
                label: Text(spotLabel(l10n, s)),
                selected: s == _spot,
                onSelected: (_) => setState(() => _spot = s),
              ),
          ]),
          Text(
            tooSoon
                ? l10n.errorBadTime
                : l10n.planSummary(_clock(_meetAt), spotLabel(l10n, _spot)),
            style: text.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: tooSoon || _busy ? null : _share,
            icon: const Icon(Icons.share_outlined),
            label: Text(l10n.inviteFriends),
          ),
          if (configured) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: tooSoon || _busy ? null : _publish,
              icon: const Icon(Icons.groups_outlined),
              label: Text(l10n.openToCommunity),
            ),
          ],
        ],
      ),
    );
  }
}
