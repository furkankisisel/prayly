import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../shared/l10n_ext.dart';
import '../../shared/ui.dart';
import '../prayer_times/data/services/notification_service.dart';
import '../prayer_times/domain/entities/prayer_time.dart';
import '../prayer_times/presentation/controllers/prayer_times_controller.dart';

const _preMinutes = [5, 10, 15, 20, 30, 45, 60];

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.watch<PrayerTimesController>();
    final on = !c.notificationsPaused;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileNotifications)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l10n.notifEnabled),
                  value: on,
                  onChanged: (_) => c.togglePauseNotifications(),
                ),
                const Divider(),
                SwitchListTile(
                  title: Text(l10n.inPrayerMode),
                  subtitle: Text(l10n.inPrayerHint),
                  value: c.inPrayerMode,
                  onChanged: (_) => c.toggleInPrayerMode(),
                ),
              ],
            ),
          ),
          if (on) ...[
            SectionTitle(l10n.notifAllPrayers),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(l10n.notificationOnTime),
                    value: c.notifyOnTime,
                    onChanged: (v) => c.updateNotificationSettings(onTime: v),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text(l10n.notificationPreTime),
                    value: c.notifyPre,
                    onChanged: (v) => c.updateNotificationSettings(pre: v),
                  ),
                  if (c.notifyPre)
                    _MinuteChips(
                      value: c.notifyPreMinutes,
                      onChanged: (m) =>
                          c.updateNotificationSettings(preMinutes: m),
                    ),
                  const Divider(),
                  ListTile(
                    title: Text(l10n.notificationSoundLabel),
                    subtitle: Text(c.currentSound.displayName(context)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final s = await showSoundSheet(context, c.currentSound);
                      if (s != null) await c.changeSound(s);
                    },
                  ),
                ],
              ),
            ),
            SectionTitle(l10n.notifPerPrayer),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, p) in _prayers.indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      title: Text(localizedPrayer(l10n, p)),
                      subtitle: Text(_summary(context, c, p)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => _PrayerOverride(prayer: p),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static const _prayers = [
    PrayerNames.imsak,
    PrayerNames.sabah,
    PrayerNames.gunes,
    PrayerNames.ogle,
    PrayerNames.ikindi,
    PrayerNames.aksam,
    PrayerNames.yatsi,
  ];

  static String _summary(
    BuildContext context,
    PrayerTimesController c,
    String p,
  ) {
    final l10n = context.l10n;
    final m = c.perPrayerNotif[p];
    if (m == null || m.isEmpty) return l10n.notifSameAsAll;
    final onTime = m['onTime'] as bool? ?? c.notifyOnTime;
    final pre = m['pre'] as bool? ?? c.notifyPre;
    final parts = [
      if (onTime) l10n.notificationOnTime,
      if (pre)
        l10n.minutesBefore(m['preMinutes'] as int? ?? c.notifyPreMinutes),
    ];
    return parts.isEmpty ? l10n.notificationToggleOff : parts.join(' · ');
  }
}

class _MinuteChips extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _MinuteChips({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final m in _preMinutes)
            ChoiceChip(
              label: Text(context.l10n.minutesShort(m)),
              selected: m == value,
              onSelected: (_) => onChanged(m),
            ),
        ],
      ),
    ),
  );
}

class _PrayerOverride extends StatelessWidget {
  final String prayer;
  const _PrayerOverride({required this.prayer});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.watch<PrayerTimesController>();
    final m = c.perPrayerNotif[prayer] ?? const {};
    final pre = m['pre'] as bool? ?? c.notifyPre;
    final soundId = (m['soundOnTime'] ?? m['sound']) as String?;
    final sound = PrayerNotificationSound.values.asNameMap()[soundId];

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              localizedPrayer(l10n, prayer),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          SwitchListTile(
            title: Text(l10n.notificationOnTime),
            value: m['onTime'] as bool? ?? c.notifyOnTime,
            onChanged: (v) => c.updatePerPrayerNotification(prayer, onTime: v),
          ),
          SwitchListTile(
            title: Text(l10n.notificationPreTime),
            value: pre,
            onChanged: (v) => c.updatePerPrayerNotification(prayer, pre: v),
          ),
          if (pre)
            _MinuteChips(
              value: m['preMinutes'] as int? ?? c.notifyPreMinutes,
              onChanged: (v) =>
                  c.updatePerPrayerNotification(prayer, preMinutes: v),
            ),
          ListTile(
            title: Text(l10n.notificationSoundLabel),
            subtitle: Text(sound?.displayName(context) ?? l10n.notifSameAsAll),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final s = await showSoundSheet(context, sound ?? c.currentSound);
              if (s != null) {
                await c.updatePerPrayerNotification(prayer, sound: s.id);
              }
            },
          ),
          if (m.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: OutlinedButton(
                onPressed: () => c.clearPerPrayerOverrides(prayer),
                child: Text(l10n.notifReset),
              ),
            ),
        ],
      ),
    );
  }
}

// Sounds ---------------------------------------------------------------------

const _beeps = {
  PrayerNotificationSound.softBell: '0.4_second_soft_8-bi-#2-1757184395518.wav',
  PrayerNotificationSound.softBellAlt:
      '0.4_second_soft_8-bi-#3-1757184395483.wav',
  PrayerNotificationSound.shortAdhan: '1_second_warm_8-bit_-1757184359004.wav',
  PrayerNotificationSound.natureBell:
      '0.5_second_cheerful_-#2-1757184376408.wav',
  PrayerNotificationSound.gentleChime:
      '0.6_second_airy_8-bi-#3-1757184382045.wav',
  PrayerNotificationSound.qanun: '0.5_second_qanun_str-#2-1757184432228.wav',
  PrayerNotificationSound.single8: '0.5_second_single_8--#3-1757184394621.wav',
  PrayerNotificationSound.twoNoteA: '0.7_second_two-note_-#1-1757184381080.wav',
  PrayerNotificationSound.twoNoteB: '0.7_second_two-note_-#2-1757184380970.wav',
  PrayerNotificationSound.softMix: '1_second_soft_mix_of-#3-1757184417575.wav',
  PrayerNotificationSound.warm8bitAlt:
      '1_second_warm_8-bit_-#2-1757184359010.wav',
  PrayerNotificationSound.clearSound:
      '4_second_clear_sound-#3-1757184424196.wav',
};

final _melodies = [
  for (final s in PrayerNotificationSound.values)
    if (s.file != null && !s.isEzan) s,
];

Future<PrayerNotificationSound?> showSoundSheet(
  BuildContext context,
  PrayerNotificationSound current,
) => showModalBottomSheet<PrayerNotificationSound>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SoundSheet(current: current),
);

/// Tapping a row plays it and selects it; nothing is saved until confirmed.
class _SoundSheet extends StatefulWidget {
  final PrayerNotificationSound current;
  const _SoundSheet({required this.current});

  @override
  State<_SoundSheet> createState() => _SoundSheetState();
}

class _SoundSheetState extends State<_SoundSheet> {
  final _player = AudioPlayer();
  late var _selected = widget.current;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _tap(PrayerNotificationSound s) async {
    setState(() => _selected = s);
    final asset = s.file == null ? _beeps[s] : '${s.file}.ogg';
    try {
      await _player.stop();
      if (asset == null) return; // the system sound cannot be previewed
      // '#' in the file names breaks asset URLs, so play from a plain file.
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/preview_${s.id}${asset.substring(asset.lastIndexOf('.'))}',
      );
      if (!await file.exists()) {
        final data = await rootBundle.load('assets/sounds/$asset');
        await file.writeAsBytes(data.buffer.asUint8List());
      }
      if (mounted && _selected == s) {
        await _player.play(DeviceFileSource(file.path));
      }
    } catch (_) {
      // The preview is a nicety; the choice itself still works.
    }
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );

  Widget _row(PrayerNotificationSound s) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
    leading: Icon(
      s == PrayerNotificationSound.system
          ? Icons.phone_android
          : Icons.play_arrow,
    ),
    title: Text(s.displayName(context)),
    subtitle: switch (s) {
      PrayerNotificationSound.longNey => Text(context.l10n.soundLongHint),
      PrayerNotificationSound.ezan => Text(context.l10n.soundEzanInfo),
      PrayerNotificationSound.ezanShort => Text(
        context.l10n.soundEzanShortInfo,
      ),
      PrayerNotificationSound.ezanBeyoglu => Text(
        context.l10n.soundEzanBeyogluInfo,
      ),
      PrayerNotificationSound.ezanKalkan => Text(
        context.l10n.soundEzanKalkanInfo,
      ),
      PrayerNotificationSound.ezanKalkanYatsi => Text(
        context.l10n.soundEzanKalkanYatsiInfo,
      ),
      PrayerNotificationSound.ezanAsim => Text(context.l10n.soundEzanAsimInfo),
      PrayerNotificationSound.ezanKalkanSabah => Text(
        context.l10n.soundEzanKalkanSabahInfo,
      ),
      PrayerNotificationSound.ezanGocek => Text(
        context.l10n.soundEzanGocekInfo,
      ),
      PrayerNotificationSound.ezanGocek2 => Text(
        context.l10n.soundEzanGocek2Info,
      ),
      PrayerNotificationSound.ezanMardin => Text(
        context.l10n.soundEzanMardinInfo,
      ),
      _ => null,
    },
    selected: s == _selected,
    trailing: s == _selected ? const Icon(Icons.check) : null,
    onTap: () => _tap(s),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            l10n.notificationSoundLabel,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              _row(PrayerNotificationSound.system),
              _heading(l10n.soundGroupEzan),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  l10n.soundEzanHint,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              for (final s in PrayerNotificationSound.values)
                if (s.isEzan) _row(s),
              _heading(l10n.soundGroupMelodies),
              for (final s in _melodies) _row(s),
              _heading(l10n.soundGroupBeeps),
              for (final s in _beeps.keys) _row(s),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(_selected),
            child: Text(l10n.dialogSave),
          ),
        ),
      ],
    );
  }
}
