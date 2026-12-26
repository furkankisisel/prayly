import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/l10n_ext.dart';
import '../../../../shared/pixel_art.dart';
import '../../../../shared/sky/pixel_sky.dart';
import '../../../../shared/sky/sky_phase.dart';
import '../../../../shared/ui.dart';
import '../../../game/presentation/game_labels.dart';
import '../../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../controllers/tracker_controller.dart';

/// Quiet for an ordinary prayer, a full dialog for a level or a new part of
/// the mosque.
Future<void> celebrate(BuildContext context, LogOutcome o) async {
  final l10n = context.l10n;
  if (o.leveledUp) {
    final phase = SkyPhase.of(
      context.read<PrayerTimesController>().current.name,
    );
    await showDialog<void>(
      context: context,
      builder: (_) => _LevelUpDialog(outcome: o, phase: phase),
    );
    return;
  }
  if (o.xpGained <= 0) {
    showMessage(context, l10n.recordUpdated);
    return;
  }
  final badge = o.newBadges.firstOrNull;
  if (badge == null) {
    showMessage(context, l10n.xpGained(o.xpGained));
    return;
  }
  showMessage(
    context,
    l10n.xpAndBadge(
      o.xpGained,
      badgeTitle(l10n, badge.metric),
      tierLabel(l10n, badge.tier),
    ),
    leading: PixelMedal(
      tier: badge.tier,
      sprite: badgeSprite(badge.metric),
      size: 48,
    ),
  );
}

class _LevelUpDialog extends StatelessWidget {
  final LogOutcome outcome;
  final SkyPhase phase;
  const _LevelUpDialog({required this.outcome, required this.phase});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final after = outcome.after;
    return Dialog(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 1100),
              builder: (_, t, _) => SizedBox(
                height: 200,
                width: double.infinity,
                // The new part appears first, then the lights come on.
                child: PixelSky(
                  phase: phase,
                  celestial: .78,
                  moon: phase.darkSky,
                  stage: t < .35 ? outcome.before.stage : after.stage,
                  lit: [for (var i = 0; i < 5; i++) t >= .5 + i * .1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.levelN(after.level),
                    textAlign: TextAlign.center,
                    style: AppTheme.figures(
                      size: 36,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    outcome.mosqueGrew
                        ? l10n.mosqueGrew(stageLabel(l10n, after.stage))
                        : l10n.levelUpBody,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.continueLabel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
