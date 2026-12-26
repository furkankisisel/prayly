import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/profile_controller.dart';
import '../../../shared/l10n_ext.dart';
import '../../../shared/ui.dart';
import '../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../data/companion_api.dart';
import '../domain/companion_models.dart';
import 'companion_controller.dart';
import 'companion_labels.dart';

/// People heading to the same mosques. Shown under the mosque list.
class CompanionSection extends StatefulWidget {
  const CompanionSection({super.key});

  @override
  State<CompanionSection> createState() => _CompanionSectionState();
}

class _CompanionSectionState extends State<CompanionSection> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.watch<CompanionController>();
    final place = context.watch<PrayerTimesController>().place;
    if (c.configured && c.profile != null && !_asked) {
      _asked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => c.refresh(place));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          l10n.companionTitle,
          trailing: c.configured && c.profile != null
              ? IconButton(
                  tooltip: l10n.qiblaRefresh,
                  onPressed: c.loading ? null : () => c.refresh(place),
                  icon: const Icon(Icons.refresh),
                )
              : null,
        ),
        if (!c.configured)
          AppCard(child: Text(l10n.companionNotReady))
        else if (c.profile == null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.companionIntro),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () async {
                    if (await showCompanionJoin(context)) {
                      await c.refresh(place);
                    }
                  },
                  child: Text(l10n.companionJoin),
                ),
              ],
            ),
          )
        else ...[
          if (c.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Notice(
                icon: Icons.cloud_off,
                text: companionError(l10n, c.error!),
                actionLabel: l10n.retry,
                onAction: () => c.refresh(place),
              ),
            ),
          if (c.plans.isEmpty && c.error == null)
            AppCard(
              child: Text(
                c.loading ? l10n.prayerTimesLoading : l10n.companionEmpty,
              ),
            ),
          for (final p in c.plans)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PlanCard(plan: p),
            ),
        ],
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final CompanionPlan plan;
  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = context.read<CompanionController>();
    final place = context.read<PrayerTimesController>().place;
    final today = plan.meetAt.day == DateTime.now().day;

    Future<void> run(Future<void> Function() f) async {
      try {
        await f();
      } on CompanionException catch (e) {
        if (context.mounted) showMessage(context, companionError(l10n, e.code));
      }
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(plan.mosqueName, style: text.titleMedium),
          const SizedBox(height: 2),
          Text(
            l10n.planLine(
              today ? l10n.trackerToday : l10n.tomorrow,
              localizedPrayer(l10n, plan.prayer),
              TimeOfDay.fromDateTime(plan.meetAt).format(context),
              spotLabel(l10n, plan.spot),
            ),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          for (final (i, m) in plan.members.indexed)
            SizedBox(
              height: 40,
              child: Row(
                children: [
                  Icon(
                    m.signal == null
                        ? Icons.person_outline
                        : signalIcon(m.signal!),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      [
                        i == 0 ? l10n.hostName(m.name) : m.name,
                        if (m.signal != null) signalLabel(l10n, m.signal!),
                      ].join(' · '),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (m.name != c.profile?.name)
                    PopupMenuButton<void>(
                      tooltip: l10n.reportTitle,
                      itemBuilder: (_) => [
                        PopupMenuItem<void>(
                          onTap: () => _confirmReport(context, m, run),
                          child: Text(l10n.reportTitle),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          if (plan.joined) ...[
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final s in Signal.values)
                  ActionChip(
                    avatar: Icon(signalIcon(s), size: 18),
                    label: Text(signalLabel(l10n, s)),
                    onPressed: () => run(() => c.send(place, plan, s)),
                  ),
              ],
            ),
            TextButton(
              onPressed: () => run(() => c.leavePlan(place, plan)),
              style: TextButton.styleFrom(foregroundColor: scheme.error),
              child: Text(plan.mine ? l10n.planCancel : l10n.planLeave),
            ),
          ] else
            FilledButton.tonal(
              onPressed: () => run(() => c.joinPlan(place, plan)),
              child: Text(l10n.planJoin),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmReport(
    BuildContext context,
    CompanionMember m,
    Future<void> Function(Future<void> Function()) run,
  ) async {
    final l10n = context.l10n;
    final c = context.read<CompanionController>();
    final place = context.read<PrayerTimesController>().place;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.reportTitle),
        content: Text(l10n.reportBody(m.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(l10n.dialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l10n.reportAction),
          ),
        ],
      ),
    );
    if (ok == true) await run(() => c.report(place, plan, m.id));
  }
}

/// Asks for a first name, the circle and the two confirmations. Returns true
/// once the profile exists on the server.
Future<bool> showCompanionJoin(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _JoinSheet(),
    ) ??
    false;

class _JoinSheet extends StatefulWidget {
  const _JoinSheet();

  @override
  State<_JoinSheet> createState() => _JoinSheetState();
}

class _JoinSheetState extends State<_JoinSheet> {
  late final _name = TextEditingController(
    text: context.read<ProfileController>().name?.split(' ').first,
  );
  Circle? _circle;
  bool _adult = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready {
    final n = _name.text.trim().length;
    return n >= 2 && n <= 20 && _circle != null && _adult && !_busy;
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<CompanionController>().saveProfile(
        CompanionProfile(name: _name.text.trim(), circle: _circle!),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on CompanionException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = companionError(context.l10n, e.code);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.companionJoin, style: text.headlineSmall),
          const SizedBox(height: 8),
          Text(l10n.companionRules),
          const SizedBox(height: 18),
          TextField(
            controller: _name,
            maxLength: 20,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.companionName,
              helperText: l10n.companionNameHelp,
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<Circle>(
            emptySelectionAllowed: true,
            segments: [
              ButtonSegment(value: Circle.men, label: Text(l10n.circleMen)),
              ButtonSegment(value: Circle.women, label: Text(l10n.circleWomen)),
            ],
            selected: {?_circle},
            onSelectionChanged: (s) => setState(() => _circle = s.firstOrNull),
          ),
          const SizedBox(height: 6),
          Text(l10n.circleHelp, style: text.bodySmall),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _adult,
            onChanged: (v) => setState(() => _adult = v ?? false),
            title: Text(l10n.companionAdult),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _ready ? _submit : null,
            child: Text(l10n.companionAccept),
          ),
        ],
      ),
    );
  }
}
