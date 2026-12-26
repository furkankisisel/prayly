import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/l10n_ext.dart';
import '../../../../shared/ui.dart';
import '../../../prayer_times/domain/entities/prayer_time.dart';
import '../controllers/tracker_controller.dart';
import '../widgets/celebrate.dart';

/// A private ledger of owed prayers, worked down one at a time.
class QadaPage extends StatelessWidget {
  const QadaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tracker = context.watch<TrackerController>();
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final unlogged = tracker.unlogged.values.fold(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.qadaTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: _Figure(value: tracker.totalOwed, label: l10n.qadaLeft),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Figure(
                  value: tracker.totalMadeUp,
                  label: l10n.qadaMadeUp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (unlogged > 0) ...[
            AppCard(
              child: Text(l10n.qadaUnlogged(unlogged), style: text.bodyMedium),
            ),
            const SizedBox(height: 12),
          ],
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final p in PrayerNames.fard) ...[
                  if (p != PrayerNames.fard.first) const Divider(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            localizedPrayer(l10n, p),
                            style: text.titleMedium,
                          ),
                        ),
                        TextButton(
                          onPressed: () => _edit(context, tracker, p),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(64, 48),
                            foregroundColor: scheme.onSurface,
                          ),
                          child: Row(
                            children: [
                              Text(
                                '${tracker.owed(p)}',
                                style: AppTheme.figures(size: 20),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        FilledButton.tonal(
                          onPressed: tracker.owed(p) == 0
                              ? null
                              : () async {
                                  HapticFeedback.lightImpact();
                                  final o = await tracker.makeUp(p);
                                  if (context.mounted) {
                                    await celebrate(context, o);
                                  }
                                },
                          child: Text(l10n.qadaPrayedOne),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _estimate(context, tracker),
            icon: const Icon(Icons.calculate_outlined),
            label: Text(l10n.qadaEstimate),
          ),
        ],
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    TrackerController tracker,
    String prayer,
  ) async {
    final l10n = context.l10n;
    final n = await _askNumber(
      context,
      title: localizedPrayer(l10n, prayer),
      label: l10n.qadaCountLabel,
      initial: tracker.owed(prayer),
    );
    if (n != null) await tracker.setOwed(prayer, n);
  }

  Future<void> _estimate(
    BuildContext context,
    TrackerController tracker,
  ) async {
    final l10n = context.l10n;
    final days = await _askNumber(
      context,
      title: l10n.qadaEstimate,
      label: l10n.qadaEstimateLabel,
      help: l10n.qadaEstimateHelp,
    );
    if (days == null || days == 0) return;
    for (final p in PrayerNames.fard) {
      await tracker.setOwed(p, tracker.owed(p) + days);
    }
  }

  static Future<int?> _askNumber(
    BuildContext context, {
    required String title,
    required String label,
    String? help,
    int? initial,
  }) => showDialog<int>(
    context: context,
    builder: (_) =>
        _NumberDialog(title: title, label: label, help: help, initial: initial),
  );
}

class _NumberDialog extends StatefulWidget {
  final String title;
  final String label;
  final String? help;
  final int? initial;
  const _NumberDialog({
    required this.title,
    required this.label,
    this.help,
    this.initial,
  });

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _field = TextEditingController(text: widget.initial?.toString());

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(int.tryParse(_field.text));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.help != null) ...[
            Text(widget.help!),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _field,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            decoration: InputDecoration(labelText: widget.label),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.dialogSave)),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  final int value;
  final String label;
  const _Figure({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$value', style: AppTheme.figures(size: 30)),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}
