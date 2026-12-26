import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/profile_controller.dart';
import '../../core/theme/app_controller.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/ui.dart';
import '../companion/data/companion_api.dart';
import '../companion/presentation/companion_controller.dart';
import '../companion/presentation/companion_labels.dart';
import '../prayer_times/domain/prayer_calculator.dart';
import '../prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'appearance_page.dart';
import 'backup.dart';
import 'notifications_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<AppController>();
    final times = context.watch<PrayerTimesController>();
    final companion = context.watch<CompanionController>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          const _ProfileCard(),
          SectionTitle(l10n.settingsTimes),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.profileNotifications),
                  subtitle: Text(
                    times.notificationsPaused
                        ? l10n.notifPaused
                        : l10n.notifSubtitle,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationsPage(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: Text(l10n.methodTitle),
                  subtitle: Text(times.method.label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final m = await _choose(
                      context,
                      l10n.methodTitle,
                      CalcMethod.values,
                      times.method,
                      (m) => m.label,
                    );
                    if (m != null) await times.changeMethod(m);
                  },
                ),
              ],
            ),
          ),
          SectionTitle(l10n.settingsLook),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: Text(l10n.lookTitle),
                  subtitle: Text(
                    '${paletteLabel(l10n, settings.palette)} · '
                    '${themeModeLabel(l10n, settings.themeMode)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AppearancePage(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.languageTitle),
                  subtitle: Text(settings.language.displayName),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final v = await _choose(
                      context,
                      l10n.languageTitle,
                      const [AppLanguage.turkish, AppLanguage.english],
                      settings.language,
                      (v) => v.displayName,
                    );
                    if (v != null) settings.setLanguage(v);
                  },
                ),
              ],
            ),
          ),
          if (defaultTargetPlatform == TargetPlatform.android) ...[
            SectionTitle(l10n.watchTitle),
            const _WatchCard(),
          ],
          if (companion.profile != null) ...[
            SectionTitle(l10n.companionTitle),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.person_remove_outlined),
                title: Text(l10n.companionDelete),
                subtitle: Text(companion.profile!.name),
                onTap: () => _deleteCompanion(context),
              ),
            ),
          ],
          if (defaultTargetPlatform == TargetPlatform.android) ...[
            SectionTitle(l10n.backupTitle),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.save_alt),
                    title: Text(l10n.backupSave),
                    subtitle: Text(l10n.backupSaveHint),
                    onTap: () => _saveBackup(context),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.settings_backup_restore),
                    title: Text(l10n.backupLoad),
                    onTap: () => _loadBackup(context),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            l10n.privacyNote,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  static Future<T?> _choose<T>(
    BuildContext context,
    String title,
    List<T> options,
    T current,
    String Function(T) label,
  ) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        for (final o in options)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            title: Text(label(o)),
            selected: o == current,
            trailing: o == current ? const Icon(Icons.check) : null,
            onTap: () => Navigator.of(sheet).pop(o),
          ),
      ],
    ),
  );

  Future<void> _saveBackup(BuildContext context) async {
    final l10n = context.l10n;
    String? message;
    try {
      if (await Backup.save()) message = l10n.backupSaved;
    } catch (_) {
      message = l10n.backupFailed;
    }
    if (message != null && context.mounted) showMessage(context, message);
  }

  Future<void> _loadBackup(BuildContext context) async {
    final l10n = context.l10n;
    try {
      final text = await Backup.pick();
      if (text == null || !context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
          title: Text(l10n.backupLoad),
          content: Text(l10n.backupLoadBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(d).pop(false),
              child: Text(l10n.dialogCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(d).pop(true),
              child: Text(l10n.backupLoad),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final prefs = await SharedPreferences.getInstance();
      if (await Backup.restore(prefs, text)) {
        await Backup.restartApp();
      } else if (context.mounted) {
        showMessage(context, l10n.backupWrongFile);
      }
    } catch (_) {
      if (context.mounted) showMessage(context, l10n.backupFailed);
    }
  }

  Future<void> _deleteCompanion(BuildContext context) async {
    final l10n = context.l10n;
    final c = context.read<CompanionController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l10n.companionDelete),
        content: Text(l10n.companionDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: Text(l10n.dialogCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(d).pop(true),
            child: Text(l10n.companionDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await c.deleteAccount();
    } on CompanionException catch (e) {
      if (context.mounted) showMessage(context, companionError(l10n, e.code));
    }
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  Future<void> _pickImage(BuildContext context) async {
    final profile = context.read<ProfileController>();
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
      );
      if (picked == null) return;
      // The picker hands out a cache file that the system may delete.
      final dir = await getApplicationDocumentsDirectory();
      final kept = await File(
        picked.path,
      ).copy('${dir.path}/avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
      final old = profile.imagePath;
      await profile.setImage(kept.path);
      if (old != null && old.startsWith(dir.path)) {
        await File(old).delete().catchError((_) => File(old));
      }
    } catch (_) {
      if (context.mounted) showMessage(context, context.l10n.photoFailed);
    }
  }

  Future<void> _editName(BuildContext context) async {
    final profile = context.read<ProfileController>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: profile.name),
    );
    if (name != null) await profile.setName(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.watch<ProfileController>();
    final path = profile.imagePath;
    final hasImage = path != null && File(path).existsSync();
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Row(
        children: [
          Semantics(
            button: true,
            label: l10n.changePhoto,
            child: InkWell(
              onTap: () => _pickImage(context),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: scheme.secondaryContainer,
                foregroundColor: scheme.onSecondaryContainer,
                backgroundImage: hasImage ? FileImage(File(path)) : null,
                child: hasImage ? null : const Icon(Icons.add_a_photo_outlined),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              profile.name ?? l10n.addName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          IconButton(
            tooltip: l10n.editName,
            onPressed: () => _editName(context),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String? initial;
  const _NameDialog({this.initial});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _field = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void save() => Navigator.of(context).pop(_field.text);
    return AlertDialog(
      title: Text(l10n.editName),
      content: TextField(
        controller: _field,
        autofocus: true,
        maxLength: 30,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: l10n.nameLabel),
        onSubmitted: (_) => save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogCancel),
        ),
        FilledButton(onPressed: save, child: Text(l10n.dialogSave)),
      ],
    );
  }
}

/// Asks the native side whether a watch with Prayly is connected.
class _WatchCard extends StatefulWidget {
  const _WatchCard();

  @override
  State<_WatchCard> createState() => _WatchCardState();
}

class _WatchCardState extends State<_WatchCard> {
  static const _channel = MethodChannel('wear');
  ({bool paired, bool installed})? _state;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check({bool sync = false}) async {
    setState(() => _busy = true);
    var state = (paired: false, installed: false);
    try {
      final r = await _channel.invokeMapMethod<String, bool>(
        sync ? 'sync' : 'status',
      );
      state = (
        paired: r?['paired'] ?? false,
        installed: r?['installed'] ?? false,
      );
    } catch (_) {
      // No Play services or no watch: treated as "not connected".
    }
    if (!mounted) return;
    setState(() {
      _state = state;
      _busy = false;
    });
    if (sync && state.installed) showMessage(context, context.l10n.watchSynced);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = _state;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.watch_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  s == null
                      ? l10n.watchChecking
                      : s.installed
                      ? l10n.watchReady
                      : s.paired
                      ? l10n.watchNoApp
                      : l10n.watchNone,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(l10n.watchHint),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _busy ? null : () => _check(sync: s?.installed ?? false),
            child: Text(
              (s?.installed ?? false) ? l10n.watchSync : l10n.watchCheckAgain,
            ),
          ),
        ],
      ),
    );
  }
}
