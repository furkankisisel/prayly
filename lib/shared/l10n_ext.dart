import 'package:flutter/widgets.dart';

import '../features/prayer_times/domain/entities/prayer_time.dart';
import '../features/prayer_times/domain/islamic_calendar.dart';
import '../gen_l10n/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Display name for a canonical [PrayerNames] id.
String localizedPrayer(AppLocalizations l10n, String name) => switch (name) {
  PrayerNames.imsak => l10n.prayerFajr,
  PrayerNames.sabah => l10n.prayerMorning,
  PrayerNames.gunes => l10n.prayerSunrise,
  PrayerNames.ogle => l10n.prayerDhuhr,
  PrayerNames.ikindi => l10n.prayerAsr,
  PrayerNames.aksam => l10n.prayerMaghrib,
  PrayerNames.yatsi => l10n.prayerIsha,
  PrayerNames.teravih => l10n.prayerTarawih,
  PrayerNames.bayram => l10n.prayerEid,
  _ => name,
};

String localizedHolyNight(AppLocalizations l10n, HolyNight n) => switch (n) {
  HolyNight.mevlid => l10n.holyMevlid,
  HolyNight.regaip => l10n.holyRegaip,
  HolyNight.mirac => l10n.holyMirac,
  HolyNight.berat => l10n.holyBerat,
  HolyNight.kadir => l10n.holyKadir,
};
