import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_controller.dart';
import '../../core/theme/app_palette.dart';
import '../../gen_l10n/app_localizations.dart';
import '../../shared/l10n_ext.dart';
import '../../shared/sky/pixel_sky.dart';
import '../../shared/sky/sky_phase.dart';
import '../../shared/ui.dart';
import '../prayer_times/presentation/controllers/prayer_times_controller.dart';

String themeModeLabel(AppLocalizations l, AppThemeMode t) => switch (t) {
  AppThemeMode.light => l.profileThemeLight,
  AppThemeMode.dark => l.profileThemeDark,
  AppThemeMode.amoled => l.profileThemeAmoled,
  AppThemeMode.system => l.profileThemeSystem,
};

String paletteLabel(AppLocalizations l, AppPalette p) => switch (p) {
  AppPalette.kandil => l.paletteKandil,
  AppPalette.cini => l.paletteCini,
  AppPalette.zumrut => l.paletteZumrut,
  AppPalette.gul => l.paletteGul,
  AppPalette.safran => l.paletteSafran,
  AppPalette.mermer => l.paletteMermer,
};

/// Light or dark and the colour theme; every tap applies at once.
class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<AppController>();
    final phase = SkyPhase.of(
      context.watch<PrayerTimesController>().current.name,
    );
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lookTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        children: [
          SectionTitle(l10n.lookMode),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final m in const [
                AppThemeMode.system,
                AppThemeMode.light,
                AppThemeMode.dark,
                AppThemeMode.amoled,
              ])
                ChoiceChip(
                  label: Text(themeModeLabel(l10n, m)),
                  selected: settings.themeMode == m,
                  onSelected: (_) => settings.setThemeMode(m),
                ),
            ],
          ),
          SectionTitle(l10n.lookPalette),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 560 ? 3 : 2;
              final width = (box.maxWidth - 12 * (columns - 1)) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in AppPalette.values)
                    SizedBox(
                      width: width.floorToDouble(),
                      child: _PaletteCard(
                        palette: p,
                        phase: phase,
                        selected: settings.palette == p,
                        onTap: () => settings.setPalette(p),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            l10n.lookHint,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  final AppPalette palette;
  final SkyPhase phase;
  final bool selected;
  final VoidCallback onTap;
  const _PaletteCard({
    required this.palette,
    required this.phase,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tones = theme.brightness == Brightness.dark
        ? palette.dark
        : palette.light;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: tones.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? tones.primary : tones.line,
            width: selected ? 3 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 96,
                child: PixelSky(
                  phase: phase,
                  palette: palette,
                  celestial: .8,
                  moon: phase.darkSky,
                  stage: 4,
                  lit: const [true, true, true, false, false],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        paletteLabel(context.l10n, palette),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: tones.ink,
                        ),
                      ),
                    ),
                    if (selected)
                      Icon(Icons.check, size: 20, color: tones.primary)
                    else
                      for (final c in [tones.primary, tones.accent])
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(left: 4),
                          color: c,
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
