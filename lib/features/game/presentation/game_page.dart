import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/l10n_ext.dart';
import '../../../shared/pixel_art.dart';
import '../../../shared/sky/pixel_sky.dart';
import '../../../shared/sky/scene_page.dart';
import '../../../shared/sky/sky_phase.dart';
import '../../../shared/ui.dart';
import '../../prayer_times/domain/entities/prayer_time.dart';
import '../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../prayer_tracker/data/prayer_tracker_storage.dart';
import '../../prayer_tracker/presentation/controllers/tracker_controller.dart';
import '../domain/game_engine.dart';
import 'game_labels.dart';

/// Sprites are drawn for a dark ground; this is it in both brightnesses.
const _tile = Color(0xFF1B2547);

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  /// The card covers the ground of the scene, not the door.
  static const _overlap = 70.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tracker = context.watch<TrackerController>();
    final times = context.watch<PrayerTimesController>();
    final game = tracker.game;
    final text = Theme.of(context).textTheme;
    final phase = SkyPhase.of(times.current.name);
    final sky = celestialAt(times.today, DateTime.now());
    final earned = game.badges.where((b) => b.tier > 0).length;

    return ScenePage(
      phase: phase,
      children: [
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: _overlap),
              child: PixelSky(
                phase: phase,
                celestial: sky.t,
                moon: sky.moon,
                stage: game.stage,
                ghostNext: true,
                lit: [
                  for (final p in PrayerNames.fard)
                    tracker.statusOf(tracker.today, p) != PrayerStatus.none,
                ],
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: MediaQuery.sizeOf(context).width * .8,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.levelN(game.level),
                            style: AppTheme.figures(size: 34, color: phase.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            stageLabel(l10n, game.stage),
                            style: text.titleMedium?.copyWith(color: phase.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: _LevelCard(game: game),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _Streak(tracker: tracker),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(l10n.buildTitle),
        ),
        _Stages(stage: game.stage, phase: phase),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                l10n.questsToday,
                trailing: _DoneCount(game.dailyQuests),
              ),
              _Quests(game.dailyQuests),
              SectionTitle(
                l10n.questsWeek,
                trailing: _DoneCount(game.weeklyQuests),
              ),
              _Quests(game.weeklyQuests),
              SectionTitle(
                l10n.badgesTitle,
                trailing: _Faint(l10n.badgesEarned(earned, game.badges.length)),
              ),
              _Badges(game.badges),
              const SizedBox(height: 24),
              const _XpTable(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Faint extends StatelessWidget {
  final String text;
  const _Faint(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _DoneCount extends StatelessWidget {
  final List<QuestProgress> quests;
  const _DoneCount(this.quests);

  @override
  Widget build(BuildContext context) => _Faint(
    context.l10n.questsDone(quests.where((q) => q.done).length, quests.length),
  );
}

/// Where you are between two levels. It overlaps the scene by a fixed amount,
/// so its height must not depend on what it says.
class _LevelCard extends StatelessWidget {
  final GameSnapshot game;
  const _LevelCard({required this.game});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          PixelMedal(tier: 3, text: '${game.level}'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Line(
                  l10n.xpProgress(game.xpIntoLevel, game.xpForNext),
                  Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder(
                  tween: Tween(begin: 0.0, end: game.levelRatio),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) =>
                      PixelBar(value: v, height: 12, segments: 16),
                ),
                const SizedBox(height: 8),
                _Line(
                  l10n.xpToLevel(
                    game.xpForNext - game.xpIntoLevel,
                    game.level + 1,
                  ),
                  Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One line that shrinks before it would wrap.
class _Line extends StatelessWidget {
  final String text;
  final TextStyle? style;
  const _Line(this.text, this.style);

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, style: style, maxLines: 1),
  );
}

class _Streak extends StatelessWidget {
  final TrackerController tracker;
  const _Streak({required this.tracker});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = tracker.game;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final faint = Color.lerp(
      scheme.surfaceContainerLowest,
      scheme.onSurfaceVariant,
      .4,
    )!;
    final today = tracker.today;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PixelIcon(
                Sprite.flame,
                size: 48,
                faded: game.streak == 0 ? faint : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${game.streak}',
                      style: AppTheme.figures(
                        size: 30,
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      l10n.streakLabel,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                label: l10n.shieldsCount(game.shields),
                child: Row(
                  children: [
                    for (var i = 0; i < GameRules.maxShields; i++)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: PixelIcon(
                          Sprite.shield,
                          size: 36,
                          faded: i < game.shields ? null : faint,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 6; i >= 0; i--)
                Expanded(
                  child: _Day(
                    DateTime(today.year, today.month, today.day - i),
                    tracker,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            game.streak == 0 && game.bestStreak == 0
                ? l10n.streakNone
                : l10n.streakHint(game.bestStreak),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// A day as a small column of five cells, filled from the bottom.
class _Day extends StatelessWidget {
  final DateTime day;
  final TrackerController tracker;
  const _Day(this.day, this.tracker);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final logged = tracker.loggedOn(day);
    final excused = tracker.isExcused(day);
    final today = day == tracker.today;
    final locale = Localizations.localeOf(context).toString();
    return Semantics(
      label: '${DateFormat.EEEE(locale).format(day)} $logged/5',
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 4; i >= 0; i--)
              Container(
                width: 24,
                height: 6,
                margin: const EdgeInsets.only(bottom: 2),
                color: excused
                    ? scheme.outlineVariant
                    : i < logged
                    ? barColor(context)
                    : PrayerColors.of(context).empty,
              ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                DateFormat.E(locale).format(day),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: today ? FontWeight.w800 : FontWeight.w500,
                  color: today ? scheme.onSurface : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The mosque at each stage, from a small prayer room to the full complex.
class _Stages extends StatefulWidget {
  final int stage;
  final SkyPhase phase;
  const _Stages({required this.stage, required this.phase});

  @override
  State<_Stages> createState() => _StagesState();
}

class _StagesState extends State<_Stages> {
  static const _width = 144.0, _gap = 10.0;

  // Opens with the current stage in view and the one before it peeking in.
  late final _scroll = ScrollController(
    initialScrollOffset: widget.stage < 2
        ? 0
        : (widget.stage - 1) * (_width + _gap) + _width * .6,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < GameRules.stageLevels.length; i++)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  end: i == GameRules.stageLevels.length - 1 ? 0 : _gap,
                ),
                child: SizedBox(
                  width: _width,
                  child: Material(
                    color: scheme.surfaceContainerLowest,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: i == widget.stage
                          ? BorderSide(color: scheme.secondary, width: 3)
                          : BorderSide.none,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 92, child: _scene(i, scheme)),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stageLabel(l10n, i),
                                style: text.titleSmall?.copyWith(height: 1.2),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                i <= widget.stage
                                    ? l10n.stageDone
                                    : l10n.levelN(GameRules.stageLevels[i]),
                                style: text.labelMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _scene(int i, ColorScheme scheme) {
    final open = i <= widget.stage;
    final sky = PixelSky(
      phase: widget.phase,
      celestial: .9,
      moon: widget.phase.darkSky,
      stage: i,
      lit: List.filled(5, open),
    );
    if (open) return sky;
    return Stack(
      fit: StackFit.expand,
      children: [
        sky,
        ColoredBox(color: scheme.surfaceContainerHigh.withValues(alpha: .72)),
        const Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: EdgeInsets.all(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _tile,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: EdgeInsets.all(5),
                child: PixelIcon(Sprite.lock, size: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Quests extends StatelessWidget {
  final List<QuestProgress> quests;
  const _Quests(this.quests);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final done = PrayerColors.of(context).congregation;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          for (final q in quests)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _tile,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: PixelIcon(questSprite(q.def.metric), size: 36),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          questLabel(l10n, q.def),
                          style: text.titleMedium?.copyWith(height: 1.25),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: PixelBar(
                                value: q.ratio,
                                segments: q.def.target,
                                height: 8,
                                color: q.done ? done : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              '${q.value.clamp(0, q.def.target)}/${q.def.target}',
                              style: text.labelLarge,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    children: [
                      if (q.done) Icon(Icons.check, size: 20, color: done),
                      Text(
                        l10n.plusXp(q.def.xp),
                        style: text.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: q.done ? done : scheme.secondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  final List<BadgeProgress> badges;
  const _Badges(this.badges);

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    child: LayoutBuilder(
      builder: (context, box) {
        // Fewer columns when the text is large, so titles stay whole.
        final ideal = MediaQuery.textScalerOf(context).scale(100);
        final columns = (box.maxWidth / ideal).floor().clamp(2, 5);
        return Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final b in badges)
              SizedBox(
                width: (box.maxWidth / columns).floorToDouble(),
                child: _BadgeCell(b),
              ),
          ],
        );
      },
    ),
  );
}

class _BadgeCell extends StatelessWidget {
  final BadgeProgress badge;
  const _BadgeCell(this.badge);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final earned = badge.tier > 0;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _BadgeSheet(badge),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          children: [
            PixelMedal(tier: badge.tier, sprite: badgeSprite(badge.metric)),
            const SizedBox(height: 6),
            Text(
              badgeTitle(l10n, badge.metric),
              textAlign: TextAlign.center,
              style: text.labelLarge?.copyWith(
                height: 1.2,
                color: earned ? null : muted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              earned
                  ? tierLabel(l10n, badge.tier)
                  : '${badge.value}/${badge.nextTarget}',
              textAlign: TextAlign.center,
              style: text.labelMedium?.copyWith(
                color: earned ? tierColor(context, badge.tier) : muted,
                fontWeight: earned ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeSheet extends StatelessWidget {
  final BadgeProgress badge;
  const _BadgeSheet(this.badge);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final sprite = badgeSprite(badge.metric);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: PixelMedal(tier: badge.tier, sprite: sprite, size: 144),
          ),
          const SizedBox(height: 14),
          Text(
            badgeTitle(l10n, badge.metric),
            textAlign: TextAlign.center,
            style: text.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            badgeDescription(l10n, badge.metric),
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: muted),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, target) in badge.tiers.indexed)
                Expanded(
                  child: Column(
                    children: [
                      PixelMedal(
                        tier: badge.value >= target ? i + 1 : 0,
                        sprite: sprite,
                        size: 48,
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tierLabel(l10n, i + 1),
                          style: text.labelLarge,
                        ),
                      ),
                      Text(
                        '$target',
                        style: text.labelMedium?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          PixelBar(value: badge.ratio, height: 12),
          const SizedBox(height: 8),
          Text(
            badge.maxed
                ? l10n.badgeMaxed
                : l10n.badgeNext(
                    tierLabel(l10n, badge.tier + 1),
                    badge.nextTarget - badge.value,
                  ),
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _XpTable extends StatelessWidget {
  const _XpTable();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final rows = [
      (l10n.xpHome, GameRules.home),
      (l10n.xpMosqueAlone, GameRules.mosqueAlone),
      (l10n.xpCongregation, GameRules.congregation),
      (l10n.xpMosqueCongregation, GameRules.mosqueCongregation),
      (l10n.xpQada, GameRules.qada),
      (l10n.xpNewMosque, GameRules.newMosque),
      (l10n.xpFullDay, GameRules.fullDay),
    ];
    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        shape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(l10n.howXpWorks, style: text.titleMedium),
        children: [
          for (final (label, xp) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: text.bodyMedium)),
                  Text(l10n.plusXp(xp), style: text.labelLarge),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(l10n.gameIntent, style: text.bodySmall),
        ],
      ),
    );
  }
}
