import 'package:flutter/material.dart';

import '../../../gen_l10n/app_localizations.dart';
import '../../../shared/pixel_art.dart';
import '../domain/game_engine.dart';

String questLabel(AppLocalizations l, QuestDef q) => switch (q.id) {
  'onTime3' => l.questOnTime(3),
  'onTime5' => l.questOnTime(5),
  'morning' => l.questMorning,
  'congregation1' => l.questCongregation(1),
  'congregation2' => l.questCongregation(2),
  'mosque1' => l.questMosque,
  'weekFriday' => l.questWeekFriday,
  'weekFull5' => l.questWeekFull(q.target),
  'weekMorning4' => l.questWeekMorning(q.target),
  'weekCongregation7' => l.questCongregation(q.target),
  'weekActive7' => l.questWeekActive,
  _ => q.id,
};

String stageLabel(AppLocalizations l, int stage) => switch (stage) {
  0 => l.stage0,
  1 => l.stage1,
  2 => l.stage2,
  3 => l.stage3,
  4 => l.stage4,
  5 => l.stage5,
  6 => l.stage6,
  _ => l.stage7,
};

String badgeTitle(AppLocalizations l, BadgeMetric m) => switch (m) {
  BadgeMetric.prayers => l.badgePrayers,
  BadgeMetric.bestStreak => l.badgeStreak,
  BadgeMetric.fullDays => l.badgeFullDays,
  BadgeMetric.congregation => l.badgeCongregation,
  BadgeMetric.morning => l.badgeMorning,
  BadgeMetric.mosques => l.badgeMosques,
  BadgeMetric.regular => l.badgeRegular,
  BadgeMetric.friday => l.badgeFriday,
  BadgeMetric.qada => l.badgeQada,
  BadgeMetric.tarawih => l.badgeTarawih,
};

String badgeDescription(AppLocalizations l, BadgeMetric m) => switch (m) {
  BadgeMetric.prayers => l.badgePrayersDesc,
  BadgeMetric.bestStreak => l.badgeStreakDesc,
  BadgeMetric.fullDays => l.badgeFullDaysDesc,
  BadgeMetric.congregation => l.badgeCongregationDesc,
  BadgeMetric.morning => l.badgeMorningDesc,
  BadgeMetric.mosques => l.badgeMosquesDesc,
  BadgeMetric.regular => l.badgeRegularDesc,
  BadgeMetric.friday => l.badgeFridayDesc,
  BadgeMetric.qada => l.badgeQadaDesc,
  BadgeMetric.tarawih => l.badgeTarawihDesc,
};

Sprite badgeSprite(BadgeMetric m) => switch (m) {
  BadgeMetric.prayers => Sprite.rug,
  BadgeMetric.bestStreak => Sprite.flame,
  BadgeMetric.fullDays => Sprite.calendar,
  BadgeMetric.congregation => Sprite.people,
  BadgeMetric.morning => Sprite.sunrise,
  BadgeMetric.mosques => Sprite.mapPin,
  BadgeMetric.regular => Sprite.mosque,
  BadgeMetric.friday => Sprite.minbar,
  BadgeMetric.qada => Sprite.hourglass,
  BadgeMetric.tarawih => Sprite.crescent,
};

Sprite questSprite(QuestMetric m) => switch (m) {
  QuestMetric.onTime => Sprite.clock,
  QuestMetric.congregation => Sprite.people,
  QuestMetric.mosque => Sprite.mosque,
  QuestMetric.morning => Sprite.sunrise,
  QuestMetric.fullDays => Sprite.calendar,
  QuestMetric.friday => Sprite.minbar,
  QuestMetric.activeDays => Sprite.rug,
};

String tierLabel(AppLocalizations l, int tier) => switch (tier) {
  1 => l.rarityBronze,
  2 => l.raritySilver,
  3 => l.rarityGold,
  4 => l.rarityDiamond,
  _ => l.badgeLocked,
};

Color tierColor(BuildContext context, int tier) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (tier) {
    1 => dark ? const Color(0xFFD9975F) : const Color(0xFF995522),
    2 => dark ? const Color(0xFFC5CEDD) : const Color(0xFF5F6B82),
    3 => dark ? const Color(0xFFF7B239) : const Color(0xFF946200),
    4 => dark ? const Color(0xFF7CE0EE) : const Color(0xFF0B7385),
    _ => Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: .6),
  };
}
