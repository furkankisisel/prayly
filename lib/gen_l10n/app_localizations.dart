import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen_l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @navigationTracker.
  ///
  /// In tr, this message translates to:
  /// **'Takip'**
  String get navigationTracker;

  /// No description provided for @navigationQibla.
  ///
  /// In tr, this message translates to:
  /// **'Kıble'**
  String get navigationQibla;

  /// No description provided for @prayerTimesLoading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor'**
  String get prayerTimesLoading;

  /// No description provided for @prayerTimesNoResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı'**
  String get prayerTimesNoResults;

  /// No description provided for @prayerFajr.
  ///
  /// In tr, this message translates to:
  /// **'İmsak'**
  String get prayerFajr;

  /// No description provided for @prayerMorning.
  ///
  /// In tr, this message translates to:
  /// **'Sabah'**
  String get prayerMorning;

  /// No description provided for @prayerSunrise.
  ///
  /// In tr, this message translates to:
  /// **'Güneş'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In tr, this message translates to:
  /// **'Öğle'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In tr, this message translates to:
  /// **'İkindi'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In tr, this message translates to:
  /// **'Yatsı'**
  String get prayerIsha;

  /// No description provided for @trackerToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get trackerToday;

  /// No description provided for @statusMakeup.
  ///
  /// In tr, this message translates to:
  /// **'Kaza'**
  String get statusMakeup;

  /// No description provided for @statusPrayed.
  ///
  /// In tr, this message translates to:
  /// **'Kıldım'**
  String get statusPrayed;

  /// No description provided for @statusCongregation.
  ///
  /// In tr, this message translates to:
  /// **'Cemaatle'**
  String get statusCongregation;

  /// No description provided for @qiblaRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get qiblaRefresh;

  /// No description provided for @profileThemeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get profileThemeDark;

  /// No description provided for @profileThemeAmoled.
  ///
  /// In tr, this message translates to:
  /// **'AMOLED'**
  String get profileThemeAmoled;

  /// No description provided for @profileThemeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get profileThemeSystem;

  /// No description provided for @profileNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get profileNotifications;

  /// No description provided for @notificationSoundLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim Sesi'**
  String get notificationSoundLabel;

  /// No description provided for @notificationPreTime.
  ///
  /// In tr, this message translates to:
  /// **'Vakit Öncesi Bildirim'**
  String get notificationPreTime;

  /// No description provided for @notificationOnTime.
  ///
  /// In tr, this message translates to:
  /// **'Vaktinde bildirim'**
  String get notificationOnTime;

  /// No description provided for @notificationToggleOff.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get notificationToggleOff;

  /// No description provided for @minutesShort.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String minutesShort(int minutes);

  /// No description provided for @soundNameSystem.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun sesi'**
  String get soundNameSystem;

  /// No description provided for @soundNameSoftBell.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak Zil'**
  String get soundNameSoftBell;

  /// No description provided for @soundNameSoftBellAlt.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak Zil (Alternatif)'**
  String get soundNameSoftBellAlt;

  /// No description provided for @soundNameShortAdhan.
  ///
  /// In tr, this message translates to:
  /// **'Sıcak 8-bit'**
  String get soundNameShortAdhan;

  /// No description provided for @soundNameNatureBell.
  ///
  /// In tr, this message translates to:
  /// **'Neşeli'**
  String get soundNameNatureBell;

  /// No description provided for @soundNameGentleChime.
  ///
  /// In tr, this message translates to:
  /// **'Hafif'**
  String get soundNameGentleChime;

  /// No description provided for @soundNameQanun.
  ///
  /// In tr, this message translates to:
  /// **'Kanun'**
  String get soundNameQanun;

  /// No description provided for @soundNameSingle8.
  ///
  /// In tr, this message translates to:
  /// **'Tek Nota 8-bit'**
  String get soundNameSingle8;

  /// No description provided for @soundNameTwoNoteA.
  ///
  /// In tr, this message translates to:
  /// **'İki Nota A'**
  String get soundNameTwoNoteA;

  /// No description provided for @soundNameTwoNoteB.
  ///
  /// In tr, this message translates to:
  /// **'İki Nota B'**
  String get soundNameTwoNoteB;

  /// No description provided for @soundNameSoftMix.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak Karışık'**
  String get soundNameSoftMix;

  /// No description provided for @soundNameWarm8bitAlt.
  ///
  /// In tr, this message translates to:
  /// **'Sıcak 8-bit 2'**
  String get soundNameWarm8bitAlt;

  /// No description provided for @soundNameClearSound.
  ///
  /// In tr, this message translates to:
  /// **'Net Uzun Ses'**
  String get soundNameClearSound;

  /// No description provided for @soundNameSystemAlarm.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Alarmı'**
  String get soundNameSystemAlarm;

  /// No description provided for @soundNameSystemNotification.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Bildirimi'**
  String get soundNameSystemNotification;

  /// No description provided for @soundNameSystemRingtone.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Zil Sesi'**
  String get soundNameSystemRingtone;

  /// No description provided for @notificationTitleOnTime.
  ///
  /// In tr, this message translates to:
  /// **'Vakit: {prayerName}'**
  String notificationTitleOnTime(String prayerName);

  /// No description provided for @notificationBodyOnTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat {time}'**
  String notificationBodyOnTime(String time);

  /// No description provided for @notificationTitlePre.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşıyor: {prayerName}'**
  String notificationTitlePre(String prayerName);

  /// No description provided for @notificationBodyPre.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk kaldı'**
  String notificationBodyPre(int minutes);

  /// No description provided for @dialogCancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get dialogCancel;

  /// No description provided for @dialogSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get dialogSave;

  /// No description provided for @rarityBronze.
  ///
  /// In tr, this message translates to:
  /// **'Bronz'**
  String get rarityBronze;

  /// No description provided for @raritySilver.
  ///
  /// In tr, this message translates to:
  /// **'Gümüş'**
  String get raritySilver;

  /// No description provided for @rarityGold.
  ///
  /// In tr, this message translates to:
  /// **'Altın'**
  String get rarityGold;

  /// No description provided for @rarityDiamond.
  ///
  /// In tr, this message translates to:
  /// **'Elmas'**
  String get rarityDiamond;

  /// No description provided for @backupTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek'**
  String get backupTitle;

  /// No description provided for @backupSave.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle'**
  String get backupSave;

  /// No description provided for @backupSaveHint.
  ///
  /// In tr, this message translates to:
  /// **'Namaz kayıtların ve ayarların tek bir dosyaya yazılır'**
  String get backupSaveHint;

  /// No description provided for @backupLoad.
  ///
  /// In tr, this message translates to:
  /// **'Yedeği yükle'**
  String get backupLoad;

  /// No description provided for @backupLoadBody.
  ///
  /// In tr, this message translates to:
  /// **'Yedekteki kayıtlar ve ayarlar bu uygulamadakilerin yerine geçer. Uygulama yeniden başlar.'**
  String get backupLoadBody;

  /// No description provided for @backupSaved.
  ///
  /// In tr, this message translates to:
  /// **'Yedek kaydedildi'**
  String get backupSaved;

  /// No description provided for @backupFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dosya okunamadı ya da yazılamadı'**
  String get backupFailed;

  /// No description provided for @backupWrongFile.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir Prayly yedeği değil'**
  String get backupWrongFile;

  /// No description provided for @soundEzanHint.
  ///
  /// In tr, this message translates to:
  /// **'Ezanın sonu: iki tekbir ve lâ ilâhe illallah. Beş vakit girdiğinde okunur. İmsak, güneş ve vakit öncesi bildirimlerde telefonun sesi çalar.'**
  String get soundEzanHint;

  /// No description provided for @soundEzan.
  ///
  /// In tr, this message translates to:
  /// **'Ezan'**
  String get soundEzan;

  /// No description provided for @soundEzanInfo.
  ///
  /// In tr, this message translates to:
  /// **'30 sn'**
  String get soundEzanInfo;

  /// No description provided for @soundEzanShort.
  ///
  /// In tr, this message translates to:
  /// **'Ezan, sade okuyuş'**
  String get soundEzanShort;

  /// No description provided for @soundEzanShortInfo.
  ///
  /// In tr, this message translates to:
  /// **'14 sn'**
  String get soundEzanShortInfo;

  /// No description provided for @soundEzanBeyoglu.
  ///
  /// In tr, this message translates to:
  /// **'Beyoğlu, akşam ezanı'**
  String get soundEzanBeyoglu;

  /// No description provided for @soundEzanBeyogluInfo.
  ///
  /// In tr, this message translates to:
  /// **'Sokaktan kayıt, 18 sn'**
  String get soundEzanBeyogluInfo;

  /// No description provided for @soundEzanKalkan.
  ///
  /// In tr, this message translates to:
  /// **'Kalkan, akşam ezanı'**
  String get soundEzanKalkan;

  /// No description provided for @soundEzanKalkanInfo.
  ///
  /// In tr, this message translates to:
  /// **'16 sn'**
  String get soundEzanKalkanInfo;

  /// No description provided for @soundEzanKalkanYatsi.
  ///
  /// In tr, this message translates to:
  /// **'Kalkan, yatsı ezanı'**
  String get soundEzanKalkanYatsi;

  /// No description provided for @soundEzanKalkanYatsiInfo.
  ///
  /// In tr, this message translates to:
  /// **'37 sn'**
  String get soundEzanKalkanYatsiInfo;

  /// No description provided for @soundEzanAsim.
  ///
  /// In tr, this message translates to:
  /// **'Asim Javed'**
  String get soundEzanAsim;

  /// No description provided for @soundEzanAsimInfo.
  ///
  /// In tr, this message translates to:
  /// **'34 sn'**
  String get soundEzanAsimInfo;

  /// No description provided for @soundEzanKalkanSabah.
  ///
  /// In tr, this message translates to:
  /// **'Kalkan, sabah ezanı'**
  String get soundEzanKalkanSabah;

  /// No description provided for @soundEzanKalkanSabahInfo.
  ///
  /// In tr, this message translates to:
  /// **'36 sn'**
  String get soundEzanKalkanSabahInfo;

  /// No description provided for @soundEzanGocek.
  ///
  /// In tr, this message translates to:
  /// **'Göcek, sabah ezanı'**
  String get soundEzanGocek;

  /// No description provided for @soundEzanGocekInfo.
  ///
  /// In tr, this message translates to:
  /// **'35 sn'**
  String get soundEzanGocekInfo;

  /// No description provided for @soundEzanGocek2.
  ///
  /// In tr, this message translates to:
  /// **'Göcek, sabah ezanı 2'**
  String get soundEzanGocek2;

  /// No description provided for @soundEzanGocek2Info.
  ///
  /// In tr, this message translates to:
  /// **'Tekneden kayıt, 31 sn'**
  String get soundEzanGocek2Info;

  /// No description provided for @soundEzanMardin.
  ///
  /// In tr, this message translates to:
  /// **'Mardin'**
  String get soundEzanMardin;

  /// No description provided for @soundEzanMardinInfo.
  ///
  /// In tr, this message translates to:
  /// **'37 sn'**
  String get soundEzanMardinInfo;

  /// No description provided for @soundGroupEzan.
  ///
  /// In tr, this message translates to:
  /// **'Ezan'**
  String get soundGroupEzan;

  /// No description provided for @soundNey.
  ///
  /// In tr, this message translates to:
  /// **'Ney'**
  String get soundNey;

  /// No description provided for @soundKanunMelody.
  ///
  /// In tr, this message translates to:
  /// **'Kanun ezgisi'**
  String get soundKanunMelody;

  /// No description provided for @soundUd.
  ///
  /// In tr, this message translates to:
  /// **'Ud'**
  String get soundUd;

  /// No description provided for @soundKalimba.
  ///
  /// In tr, this message translates to:
  /// **'Kalimba'**
  String get soundKalimba;

  /// No description provided for @soundBowl.
  ///
  /// In tr, this message translates to:
  /// **'Tas tınısı'**
  String get soundBowl;

  /// No description provided for @soundGlass.
  ///
  /// In tr, this message translates to:
  /// **'Cam tınısı'**
  String get soundGlass;

  /// No description provided for @soundChimes.
  ///
  /// In tr, this message translates to:
  /// **'Rüzgâr çanı'**
  String get soundChimes;

  /// No description provided for @soundWater.
  ///
  /// In tr, this message translates to:
  /// **'Şadırvan'**
  String get soundWater;

  /// No description provided for @soundBirds.
  ///
  /// In tr, this message translates to:
  /// **'Seher kuşları'**
  String get soundBirds;

  /// No description provided for @soundDrum.
  ///
  /// In tr, this message translates to:
  /// **'Ramazan davulu'**
  String get soundDrum;

  /// No description provided for @soundPixelTune.
  ///
  /// In tr, this message translates to:
  /// **'Piksel ezgi'**
  String get soundPixelTune;

  /// No description provided for @soundLongNey.
  ///
  /// In tr, this message translates to:
  /// **'Uzun ney'**
  String get soundLongNey;

  /// No description provided for @soundLongHint.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık 20 saniye'**
  String get soundLongHint;

  /// No description provided for @soundGroupMelodies.
  ///
  /// In tr, this message translates to:
  /// **'Ezgiler'**
  String get soundGroupMelodies;

  /// No description provided for @soundGroupBeeps.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bipler'**
  String get soundGroupBeeps;

  /// No description provided for @lookTitle.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get lookTitle;

  /// No description provided for @lookMode.
  ///
  /// In tr, this message translates to:
  /// **'Açık ya da koyu'**
  String get lookMode;

  /// No description provided for @lookPalette.
  ///
  /// In tr, this message translates to:
  /// **'Renk teması'**
  String get lookPalette;

  /// No description provided for @lookHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğin renkler cami sahnesine ve telefon widget’larına da işler.'**
  String get lookHint;

  /// No description provided for @paletteKandil.
  ///
  /// In tr, this message translates to:
  /// **'Kandil'**
  String get paletteKandil;

  /// No description provided for @paletteCini.
  ///
  /// In tr, this message translates to:
  /// **'Çini'**
  String get paletteCini;

  /// No description provided for @paletteZumrut.
  ///
  /// In tr, this message translates to:
  /// **'Zümrüt'**
  String get paletteZumrut;

  /// No description provided for @paletteGul.
  ///
  /// In tr, this message translates to:
  /// **'Gül'**
  String get paletteGul;

  /// No description provided for @paletteSafran.
  ///
  /// In tr, this message translates to:
  /// **'Safran'**
  String get paletteSafran;

  /// No description provided for @paletteMermer.
  ///
  /// In tr, this message translates to:
  /// **'Mermer'**
  String get paletteMermer;

  /// No description provided for @xpProgress.
  ///
  /// In tr, this message translates to:
  /// **'{xp} / {total} XP'**
  String xpProgress(int xp, int total);

  /// No description provided for @buildTitle.
  ///
  /// In tr, this message translates to:
  /// **'Caminin yapımı'**
  String get buildTitle;

  /// No description provided for @stageDone.
  ///
  /// In tr, this message translates to:
  /// **'Yapıldı'**
  String get stageDone;

  /// No description provided for @streakLabel.
  ///
  /// In tr, this message translates to:
  /// **'günlük seri'**
  String get streakLabel;

  /// No description provided for @streakNone.
  ///
  /// In tr, this message translates to:
  /// **'Bugün beş vakti işaretle, serin başlasın.'**
  String get streakNone;

  /// No description provided for @questsDone.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} tamam'**
  String questsDone(int done, int total);

  /// No description provided for @badgesEarned.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} kazanıldı'**
  String badgesEarned(int done, int total);

  /// No description provided for @badgeNext.
  ///
  /// In tr, this message translates to:
  /// **'{tier} için {count} kaldı'**
  String badgeNext(String tier, int count);

  /// No description provided for @badgeMaxed.
  ///
  /// In tr, this message translates to:
  /// **'En üst kademe'**
  String get badgeMaxed;

  /// No description provided for @navToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get navToday;

  /// No description provided for @navMosques.
  ///
  /// In tr, this message translates to:
  /// **'Camiler'**
  String get navMosques;

  /// No description provided for @navLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye'**
  String get navLevel;

  /// No description provided for @logAction.
  ///
  /// In tr, this message translates to:
  /// **'İşaretle'**
  String get logAction;

  /// No description provided for @prayerTarawih.
  ///
  /// In tr, this message translates to:
  /// **'Teravih'**
  String get prayerTarawih;

  /// No description provided for @prayerEid.
  ///
  /// In tr, this message translates to:
  /// **'Bayram namazı'**
  String get prayerEid;

  /// No description provided for @holyMevlid.
  ///
  /// In tr, this message translates to:
  /// **'Mevlid Kandili'**
  String get holyMevlid;

  /// No description provided for @holyRegaip.
  ///
  /// In tr, this message translates to:
  /// **'Regaip Kandili'**
  String get holyRegaip;

  /// No description provided for @holyMirac.
  ///
  /// In tr, this message translates to:
  /// **'Miraç Kandili'**
  String get holyMirac;

  /// No description provided for @holyBerat.
  ///
  /// In tr, this message translates to:
  /// **'Berat Kandili'**
  String get holyBerat;

  /// No description provided for @holyKadir.
  ///
  /// In tr, this message translates to:
  /// **'Kadir Gecesi'**
  String get holyKadir;

  /// No description provided for @currentLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konumun'**
  String get currentLocation;

  /// No description provided for @locating.
  ///
  /// In tr, this message translates to:
  /// **'Konum bulunuyor…'**
  String get locating;

  /// No description provided for @useMyLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konumumu kullan'**
  String get useMyLocation;

  /// No description provided for @locationFailed.
  ///
  /// In tr, this message translates to:
  /// **'Konum alınamadı. Konum iznini ve GPS’i kontrol et ya da şehrini ara.'**
  String get locationFailed;

  /// No description provided for @searchCity.
  ///
  /// In tr, this message translates to:
  /// **'Şehir veya ilçe ara'**
  String get searchCity;

  /// No description provided for @searchOffline.
  ///
  /// In tr, this message translates to:
  /// **'Arama için internet gerekli. Bağlantını kontrol edip yeniden yaz.'**
  String get searchOffline;

  /// No description provided for @timeUntil.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} vaktine'**
  String timeUntil(String prayer);

  /// No description provided for @monthTitle.
  ///
  /// In tr, this message translates to:
  /// **'30 günlük vakitler'**
  String get monthTitle;

  /// No description provided for @noticeLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konum alınamıyor. Vakitler {city} için gösteriliyor.'**
  String noticeLocation(String city);

  /// No description provided for @openSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları aç'**
  String get openSettings;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden dene'**
  String get retry;

  /// No description provided for @noticeHolyNight.
  ///
  /// In tr, this message translates to:
  /// **'Bu gece {night}'**
  String noticeHolyNight(String night);

  /// No description provided for @kerahatSunrise.
  ///
  /// In tr, this message translates to:
  /// **'Kerahat vakti: güneş doğuyor. {time} sonrasında namaz kılabilirsin.'**
  String kerahatSunrise(String time);

  /// No description provided for @kerahatZenith.
  ///
  /// In tr, this message translates to:
  /// **'Kerahat vakti: öğle {time} ile giriyor, nafile için bekle.'**
  String kerahatZenith(String time);

  /// No description provided for @kerahatSunset.
  ///
  /// In tr, this message translates to:
  /// **'Kerahat vakti: güneş {time} ile batıyor. Kılmadıysan ikindiyi geciktirme.'**
  String kerahatSunset(String time);

  /// No description provided for @noticeYesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dünden {count} vakit işaretlenmemiş.'**
  String noticeYesterday(int count);

  /// No description provided for @complete.
  ///
  /// In tr, this message translates to:
  /// **'Tamamla'**
  String get complete;

  /// No description provided for @daysCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün'**
  String daysCount(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// No description provided for @whereQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Nerede kıldın?'**
  String get whereQuestion;

  /// No description provided for @howQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl kıldın?'**
  String get howQuestion;

  /// No description provided for @notAtMosque.
  ///
  /// In tr, this message translates to:
  /// **'Camide değil'**
  String get notAtMosque;

  /// No description provided for @otherMosque.
  ///
  /// In tr, this message translates to:
  /// **'Başka cami'**
  String get otherMosque;

  /// No description provided for @unnamedMosque.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz cami'**
  String get unnamedMosque;

  /// No description provided for @prayedHint.
  ///
  /// In tr, this message translates to:
  /// **'Vaktinde, tek başına'**
  String get prayedHint;

  /// No description provided for @congregationHint.
  ///
  /// In tr, this message translates to:
  /// **'Vaktinde, cemaatle'**
  String get congregationHint;

  /// No description provided for @makeupHint.
  ///
  /// In tr, this message translates to:
  /// **'Vakti çıktıktan sonra'**
  String get makeupHint;

  /// No description provided for @deleteRecord.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı sil'**
  String get deleteRecord;

  /// No description provided for @recordUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt güncellendi'**
  String get recordUpdated;

  /// No description provided for @xpGained.
  ///
  /// In tr, this message translates to:
  /// **'Allah kabul etsin. +{xp} XP'**
  String xpGained(int xp);

  /// No description provided for @xpAndBadge.
  ///
  /// In tr, this message translates to:
  /// **'+{xp} XP · Yeni rozet: {badge} ({tier})'**
  String xpAndBadge(int xp, String badge, String tier);

  /// No description provided for @levelN.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level}'**
  String levelN(int level);

  /// No description provided for @mosqueGrew.
  ///
  /// In tr, this message translates to:
  /// **'Camine yeni bir bölüm eklendi: {part}.'**
  String mosqueGrew(String part);

  /// No description provided for @levelUpBody.
  ///
  /// In tr, this message translates to:
  /// **'Allah kabul etsin. Devam ettikçe camin büyüyor.'**
  String get levelUpBody;

  /// No description provided for @continueLabel.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get continueLabel;

  /// No description provided for @mosqueSearchOrName.
  ///
  /// In tr, this message translates to:
  /// **'Cami ara veya adını yaz'**
  String get mosqueSearchOrName;

  /// No description provided for @useMosqueName.
  ///
  /// In tr, this message translates to:
  /// **'“{name}” olarak kaydet'**
  String useMosqueName(String name);

  /// No description provided for @visitedMosques.
  ///
  /// In tr, this message translates to:
  /// **'Gittiğin camiler'**
  String get visitedMosques;

  /// No description provided for @nearbyMosques.
  ///
  /// In tr, this message translates to:
  /// **'Yakın camiler'**
  String get nearbyMosques;

  /// No description provided for @mosquesFailed.
  ///
  /// In tr, this message translates to:
  /// **'Camiler yüklenemedi. İnternet bağlantını kontrol et.'**
  String get mosquesFailed;

  /// No description provided for @mosquesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'25 km içinde haritada kayıtlı cami bulunamadı.'**
  String get mosquesEmpty;

  /// No description provided for @qadaTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaza borcu'**
  String get qadaTitle;

  /// No description provided for @qadaNone.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı kaza borcun yok'**
  String get qadaNone;

  /// No description provided for @qadaOwed.
  ///
  /// In tr, this message translates to:
  /// **'{count} vakit kaldı'**
  String qadaOwed(int count);

  /// No description provided for @qadaCardHint.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş borcunu gir, kıldıkça düş'**
  String get qadaCardHint;

  /// No description provided for @qadaLeft.
  ///
  /// In tr, this message translates to:
  /// **'Kalan'**
  String get qadaLeft;

  /// No description provided for @qadaMadeUp.
  ///
  /// In tr, this message translates to:
  /// **'Kılınan'**
  String get qadaMadeUp;

  /// No description provided for @qadaUnlogged.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 günde {count} vakit işaretlenmemiş. Kılmadıysan aşağıdan borcuna ekle.'**
  String qadaUnlogged(int count);

  /// No description provided for @qadaPrayedOne.
  ///
  /// In tr, this message translates to:
  /// **'Bir kaza kıldım'**
  String get qadaPrayedOne;

  /// No description provided for @qadaCountLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kaç vakit borcun var?'**
  String get qadaCountLabel;

  /// No description provided for @qadaEstimate.
  ///
  /// In tr, this message translates to:
  /// **'Gün sayısından hesapla'**
  String get qadaEstimate;

  /// No description provided for @qadaEstimateLabel.
  ///
  /// In tr, this message translates to:
  /// **'Gün sayısı'**
  String get qadaEstimateLabel;

  /// No description provided for @qadaEstimateHelp.
  ///
  /// In tr, this message translates to:
  /// **'Kılmadığın gün sayısını yaz. Her vaktin borcuna bu kadar eklenir.'**
  String get qadaEstimateHelp;

  /// No description provided for @previousMonth.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ay'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ay'**
  String get nextMonth;

  /// No description provided for @excusedDay.
  ///
  /// In tr, this message translates to:
  /// **'Muaf gün'**
  String get excusedDay;

  /// No description provided for @excusedHint.
  ///
  /// In tr, this message translates to:
  /// **'Serin bozulmaz, kaza borcu sayılmaz'**
  String get excusedHint;

  /// No description provided for @notYet.
  ///
  /// In tr, this message translates to:
  /// **'Vakti girmedi'**
  String get notYet;

  /// No description provided for @last30Days.
  ///
  /// In tr, this message translates to:
  /// **'Son 30 gün'**
  String get last30Days;

  /// No description provided for @weakestPrayer.
  ///
  /// In tr, this message translates to:
  /// **'En çok aksayan vakit: {prayer}. Bu vakit için hatırlatma açmak iyi gelebilir.'**
  String weakestPrayer(String prayer);

  /// No description provided for @xpToLevel.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {level} için {xp} XP'**
  String xpToLevel(int xp, int level);

  /// No description provided for @streakHint.
  ///
  /// In tr, this message translates to:
  /// **'En uzun serin {best} gün. Beş vakti tam her 7 günde bir kalkan kazanırsın; kalkan, kaçan bir günü karşılar.'**
  String streakHint(int best);

  /// No description provided for @shieldsCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} kalkan'**
  String shieldsCount(int count);

  /// No description provided for @questsToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün hedefleri'**
  String get questsToday;

  /// No description provided for @questsWeek.
  ///
  /// In tr, this message translates to:
  /// **'Bu haftanın hedefleri'**
  String get questsWeek;

  /// No description provided for @badgesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get badgesTitle;

  /// No description provided for @howXpWorks.
  ///
  /// In tr, this message translates to:
  /// **'XP nasıl kazanılır?'**
  String get howXpWorks;

  /// No description provided for @plusXp.
  ///
  /// In tr, this message translates to:
  /// **'+{xp} XP'**
  String plusXp(int xp);

  /// No description provided for @questOnTime.
  ///
  /// In tr, this message translates to:
  /// **'{count} vakti zamanında kıl'**
  String questOnTime(int count);

  /// No description provided for @questMorning.
  ///
  /// In tr, this message translates to:
  /// **'Sabah namazını vaktinde kıl'**
  String get questMorning;

  /// No description provided for @questCongregation.
  ///
  /// In tr, this message translates to:
  /// **'{count} vakti cemaatle kıl'**
  String questCongregation(int count);

  /// No description provided for @questMosque.
  ///
  /// In tr, this message translates to:
  /// **'Bir vakti camide kıl'**
  String get questMosque;

  /// No description provided for @questWeekFriday.
  ///
  /// In tr, this message translates to:
  /// **'Cuma namazını cemaatle kıl'**
  String get questWeekFriday;

  /// No description provided for @questWeekFull.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün beş vakti tamamla'**
  String questWeekFull(int count);

  /// No description provided for @questWeekMorning.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün sabah namazına kalk'**
  String questWeekMorning(int count);

  /// No description provided for @questWeekActive.
  ///
  /// In tr, this message translates to:
  /// **'Her gün en az bir vakit işaretle'**
  String get questWeekActive;

  /// No description provided for @stage0.
  ///
  /// In tr, this message translates to:
  /// **'Küçük mescit'**
  String get stage0;

  /// No description provided for @stage1.
  ///
  /// In tr, this message translates to:
  /// **'Ana kubbe'**
  String get stage1;

  /// No description provided for @stage2.
  ///
  /// In tr, this message translates to:
  /// **'İlk minare'**
  String get stage2;

  /// No description provided for @stage3.
  ///
  /// In tr, this message translates to:
  /// **'İkinci minare'**
  String get stage3;

  /// No description provided for @stage4.
  ///
  /// In tr, this message translates to:
  /// **'Yan kanatlar'**
  String get stage4;

  /// No description provided for @stage5.
  ///
  /// In tr, this message translates to:
  /// **'Servili bahçe'**
  String get stage5;

  /// No description provided for @stage6.
  ///
  /// In tr, this message translates to:
  /// **'Mahya ışıkları'**
  String get stage6;

  /// No description provided for @stage7.
  ///
  /// In tr, this message translates to:
  /// **'Dört minareli külliye'**
  String get stage7;

  /// No description provided for @badgePrayers.
  ///
  /// In tr, this message translates to:
  /// **'İstikrar'**
  String get badgePrayers;

  /// No description provided for @badgePrayersDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kılınan toplam vakit'**
  String get badgePrayersDesc;

  /// No description provided for @badgeStreak.
  ///
  /// In tr, this message translates to:
  /// **'Kesintisiz'**
  String get badgeStreak;

  /// No description provided for @badgeStreakDesc.
  ///
  /// In tr, this message translates to:
  /// **'Üst üste beş vakti tam gün'**
  String get badgeStreakDesc;

  /// No description provided for @badgeFullDays.
  ///
  /// In tr, this message translates to:
  /// **'Beş vakit'**
  String get badgeFullDays;

  /// No description provided for @badgeFullDaysDesc.
  ///
  /// In tr, this message translates to:
  /// **'Beş vakti tamamlanan gün'**
  String get badgeFullDaysDesc;

  /// No description provided for @badgeCongregation.
  ///
  /// In tr, this message translates to:
  /// **'Cemaat'**
  String get badgeCongregation;

  /// No description provided for @badgeCongregationDesc.
  ///
  /// In tr, this message translates to:
  /// **'Cemaatle kılınan vakit'**
  String get badgeCongregationDesc;

  /// No description provided for @badgeMorning.
  ///
  /// In tr, this message translates to:
  /// **'Seher'**
  String get badgeMorning;

  /// No description provided for @badgeMorningDesc.
  ///
  /// In tr, this message translates to:
  /// **'Vaktinde kılınan sabah namazı'**
  String get badgeMorningDesc;

  /// No description provided for @badgeMosques.
  ///
  /// In tr, this message translates to:
  /// **'Gezgin'**
  String get badgeMosques;

  /// No description provided for @badgeMosquesDesc.
  ///
  /// In tr, this message translates to:
  /// **'Namaz kılınan farklı cami'**
  String get badgeMosquesDesc;

  /// No description provided for @badgeRegular.
  ///
  /// In tr, this message translates to:
  /// **'Müdavim'**
  String get badgeRegular;

  /// No description provided for @badgeRegularDesc.
  ///
  /// In tr, this message translates to:
  /// **'Aynı camide kılınan vakit'**
  String get badgeRegularDesc;

  /// No description provided for @badgeFriday.
  ///
  /// In tr, this message translates to:
  /// **'Cuma'**
  String get badgeFriday;

  /// No description provided for @badgeFridayDesc.
  ///
  /// In tr, this message translates to:
  /// **'Cemaatle kılınan cuma'**
  String get badgeFridayDesc;

  /// No description provided for @badgeQada.
  ///
  /// In tr, this message translates to:
  /// **'Borcunu ödeyen'**
  String get badgeQada;

  /// No description provided for @badgeQadaDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kılınan kaza'**
  String get badgeQadaDesc;

  /// No description provided for @badgeTarawih.
  ///
  /// In tr, this message translates to:
  /// **'Ramazan gecesi'**
  String get badgeTarawih;

  /// No description provided for @badgeTarawihDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kılınan teravih'**
  String get badgeTarawihDesc;

  /// No description provided for @badgeLocked.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yok'**
  String get badgeLocked;

  /// No description provided for @xpHome.
  ///
  /// In tr, this message translates to:
  /// **'Vaktinde, tek başına'**
  String get xpHome;

  /// No description provided for @xpMosqueAlone.
  ///
  /// In tr, this message translates to:
  /// **'Camide, tek başına'**
  String get xpMosqueAlone;

  /// No description provided for @xpCongregation.
  ///
  /// In tr, this message translates to:
  /// **'Cemaatle'**
  String get xpCongregation;

  /// No description provided for @xpMosqueCongregation.
  ///
  /// In tr, this message translates to:
  /// **'Camide cemaatle'**
  String get xpMosqueCongregation;

  /// No description provided for @xpQada.
  ///
  /// In tr, this message translates to:
  /// **'Kaza'**
  String get xpQada;

  /// No description provided for @xpNewMosque.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir cami'**
  String get xpNewMosque;

  /// No description provided for @xpFullDay.
  ///
  /// In tr, this message translates to:
  /// **'Beş vakti tamamlanan gün'**
  String get xpFullDay;

  /// No description provided for @gameIntent.
  ///
  /// In tr, this message translates to:
  /// **'Puanlar yalnızca düzenini görmen için. Kimseyle paylaşılmaz, sıralama yoktur.'**
  String get gameIntent;

  /// No description provided for @qiblaNoSensor.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda pusula yok. Kıble kuzeyden saat yönünde {deg}°.'**
  String qiblaNoSensor(int deg);

  /// No description provided for @qiblaStarting.
  ///
  /// In tr, this message translates to:
  /// **'Pusula başlatılıyor…'**
  String get qiblaStarting;

  /// No description provided for @qiblaFacing.
  ///
  /// In tr, this message translates to:
  /// **'Kıbleye dönüksün'**
  String get qiblaFacing;

  /// No description provided for @qiblaRight.
  ///
  /// In tr, this message translates to:
  /// **'{deg}° sağa dön'**
  String qiblaRight(int deg);

  /// No description provided for @qiblaLeft.
  ///
  /// In tr, this message translates to:
  /// **'{deg}° sola dön'**
  String qiblaLeft(int deg);

  /// No description provided for @qiblaCalibrate.
  ///
  /// In tr, this message translates to:
  /// **'Pusula kararsız. Telefonu havada 8 çizerek oynat, metal ve mıknatıstan uzak dur.'**
  String get qiblaCalibrate;

  /// No description provided for @qiblaFacts.
  ///
  /// In tr, this message translates to:
  /// **'Kıble {deg}° · Kâbe’ye {km} km'**
  String qiblaFacts(String deg, int km);

  /// No description provided for @compassN.
  ///
  /// In tr, this message translates to:
  /// **'K'**
  String get compassN;

  /// No description provided for @compassE.
  ///
  /// In tr, this message translates to:
  /// **'D'**
  String get compassE;

  /// No description provided for @compassS.
  ///
  /// In tr, this message translates to:
  /// **'G'**
  String get compassS;

  /// No description provided for @compassW.
  ///
  /// In tr, this message translates to:
  /// **'B'**
  String get compassW;

  /// No description provided for @mosquesCityCenter.
  ///
  /// In tr, this message translates to:
  /// **'Uzaklıklar {city} merkezine göre.'**
  String mosquesCityCenter(String city);

  /// No description provided for @showAll.
  ///
  /// In tr, this message translates to:
  /// **'{count} caminin tümünü göster'**
  String showAll(int count);

  /// No description provided for @reachWalk.
  ///
  /// In tr, this message translates to:
  /// **'Yürüyerek {min} dk'**
  String reachWalk(int min);

  /// No description provided for @reachLeaveIn.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} için en geç {min} dk sonra çık'**
  String reachLeaveIn(int min, String prayer);

  /// No description provided for @reachNow.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} için şimdi çık'**
  String reachNow(String prayer);

  /// No description provided for @reachLate.
  ///
  /// In tr, this message translates to:
  /// **'Yürürsen {prayer} vaktinden {min} dk sonra varırsın'**
  String reachLate(String prayer, int min);

  /// No description provided for @directions.
  ///
  /// In tr, this message translates to:
  /// **'Yol tarifi'**
  String get directions;

  /// No description provided for @cantOpenMaps.
  ///
  /// In tr, this message translates to:
  /// **'Harita uygulaması açılamadı'**
  String get cantOpenMaps;

  /// No description provided for @prayedHere.
  ///
  /// In tr, this message translates to:
  /// **'Burada {count} vakit kıldın.'**
  String prayedHere(int count);

  /// No description provided for @loggedHere.
  ///
  /// In tr, this message translates to:
  /// **'{prayer} namazını burada kıldım'**
  String loggedHere(String prayer);

  /// No description provided for @goTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte gidelim'**
  String get goTogether;

  /// No description provided for @spotGate.
  ///
  /// In tr, this message translates to:
  /// **'Ana kapı'**
  String get spotGate;

  /// No description provided for @spotFountain.
  ///
  /// In tr, this message translates to:
  /// **'Şadırvan'**
  String get spotFountain;

  /// No description provided for @spotCourtyard.
  ///
  /// In tr, this message translates to:
  /// **'Avlu'**
  String get spotCourtyard;

  /// No description provided for @signalOnMyWay.
  ///
  /// In tr, this message translates to:
  /// **'Yoldayım'**
  String get signalOnMyWay;

  /// No description provided for @signalLate.
  ///
  /// In tr, this message translates to:
  /// **'5 dk gecikeceğim'**
  String get signalLate;

  /// No description provided for @signalHere.
  ///
  /// In tr, this message translates to:
  /// **'Geldim'**
  String get signalHere;

  /// No description provided for @signalCantCome.
  ///
  /// In tr, this message translates to:
  /// **'Gelemiyorum'**
  String get signalCantCome;

  /// No description provided for @signalTea.
  ///
  /// In tr, this message translates to:
  /// **'Sonra çay içelim'**
  String get signalTea;

  /// No description provided for @errorNetwork.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. İnternetini kontrol edip yeniden dene.'**
  String get errorNetwork;

  /// No description provided for @errorPlanGone.
  ///
  /// In tr, this message translates to:
  /// **'Bu buluşma artık yok.'**
  String get errorPlanGone;

  /// No description provided for @errorPlanFull.
  ///
  /// In tr, this message translates to:
  /// **'Bu buluşma doldu (en çok 12 kişi).'**
  String get errorPlanFull;

  /// No description provided for @errorBadTime.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma saati geçmiş. Daha kısa bir süre veya sonraki vakti seç.'**
  String get errorBadTime;

  /// No description provided for @errorTooManyPlans.
  ///
  /// In tr, this message translates to:
  /// **'Aynı anda en çok 5 buluşma açabilirsin.'**
  String get errorTooManyPlans;

  /// No description provided for @errorSuspended.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın bildirimler nedeniyle incelemede.'**
  String get errorSuspended;

  /// No description provided for @errorServer.
  ///
  /// In tr, this message translates to:
  /// **'Sunucu isteği tamamlayamadı. Biraz sonra yeniden dene.'**
  String get errorServer;

  /// No description provided for @tomorrow.
  ///
  /// In tr, this message translates to:
  /// **'Yarın'**
  String get tomorrow;

  /// No description provided for @inviteText.
  ///
  /// In tr, this message translates to:
  /// **'{day} {prayer} namazına birlikte gidelim mi?\nCami: {mosque}\nSaat {time}, buluşma yeri: {spot}\n{link}'**
  String inviteText(
    String day,
    String prayer,
    String mosque,
    String time,
    String spot,
    String link,
  );

  /// No description provided for @planPublished.
  ///
  /// In tr, this message translates to:
  /// **'Buluşma açıldı. Katılanlar aşağıda görünecek.'**
  String get planPublished;

  /// No description provided for @planWhichPrayer.
  ///
  /// In tr, this message translates to:
  /// **'Hangi vakit?'**
  String get planWhichPrayer;

  /// No description provided for @planHowEarly.
  ///
  /// In tr, this message translates to:
  /// **'Ne kadar önce buluşalım?'**
  String get planHowEarly;

  /// No description provided for @planWhere.
  ///
  /// In tr, this message translates to:
  /// **'Camide nerede?'**
  String get planWhere;

  /// No description provided for @minutesBefore.
  ///
  /// In tr, this message translates to:
  /// **'{min} dk önce'**
  String minutesBefore(int min);

  /// No description provided for @planSummary.
  ///
  /// In tr, this message translates to:
  /// **'Saat {time}, {spot}'**
  String planSummary(String time, String spot);

  /// No description provided for @inviteFriends.
  ///
  /// In tr, this message translates to:
  /// **'Tanıdıklarını davet et'**
  String get inviteFriends;

  /// No description provided for @openToCommunity.
  ///
  /// In tr, this message translates to:
  /// **'Aynı camiye gidenlere aç'**
  String get openToCommunity;

  /// No description provided for @companionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte gidelim'**
  String get companionTitle;

  /// No description provided for @companionNotReady.
  ///
  /// In tr, this message translates to:
  /// **'Bir camiye dokunup “Birlikte gidelim” ile tanıdıklarını davet edebilirsin. Aynı camiye giden yeni kişilerle tanışma bölümü, topluluk sunucusu kurulunca açılacak.'**
  String get companionNotReady;

  /// No description provided for @companionIntro.
  ///
  /// In tr, this message translates to:
  /// **'Aynı camiye giden kişilerle namaza birlikte gitmek için buluşma aç ya da açılmış birine katıl.'**
  String get companionIntro;

  /// No description provided for @companionJoin.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte’ye katıl'**
  String get companionJoin;

  /// No description provided for @companionEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Yakınında açık buluşma yok. Bir camiye dokunup ilkini sen aç.'**
  String get companionEmpty;

  /// No description provided for @planLine.
  ///
  /// In tr, this message translates to:
  /// **'{day} {prayer} · saat {time} · {spot}'**
  String planLine(String day, String prayer, String time, String spot);

  /// No description provided for @hostName.
  ///
  /// In tr, this message translates to:
  /// **'{name} (açan)'**
  String hostName(String name);

  /// No description provided for @planCancel.
  ///
  /// In tr, this message translates to:
  /// **'Buluşmayı iptal et'**
  String get planCancel;

  /// No description provided for @planLeave.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıl'**
  String get planLeave;

  /// No description provided for @planJoin.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get planJoin;

  /// No description provided for @reportTitle.
  ///
  /// In tr, this message translates to:
  /// **'Engelle ve bildir'**
  String get reportTitle;

  /// No description provided for @reportBody.
  ///
  /// In tr, this message translates to:
  /// **'{name} ile birbirinizi artık görmezsiniz ve hesabı incelemeye alınır.'**
  String reportBody(String name);

  /// No description provided for @reportAction.
  ///
  /// In tr, this message translates to:
  /// **'Engelle'**
  String get reportAction;

  /// No description provided for @companionRules.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca ilk adın, açtığın buluşmalar ve seçtiğin hazır mesajlar görünür. Konumun ve namaz kayıtların kimseye gösterilmez; yakındaki buluşmaları bulmak için sunucuya yaklaşık konumun (1 km) gider. Buluşma yeri her zaman caminin kendisidir.'**
  String get companionRules;

  /// No description provided for @companionName.
  ///
  /// In tr, this message translates to:
  /// **'Görünen ad'**
  String get companionName;

  /// No description provided for @companionNameHelp.
  ///
  /// In tr, this message translates to:
  /// **'Soyadını yazma'**
  String get companionNameHelp;

  /// No description provided for @circleMen.
  ///
  /// In tr, this message translates to:
  /// **'Erkekler'**
  String get circleMen;

  /// No description provided for @circleWomen.
  ///
  /// In tr, this message translates to:
  /// **'Kadınlar'**
  String get circleWomen;

  /// No description provided for @circleHelp.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca seçtiğin gruptakiler seni görür. Sonradan değişmez.'**
  String get circleHelp;

  /// No description provided for @companionAdult.
  ///
  /// In tr, this message translates to:
  /// **'18 yaşından büyüğüm'**
  String get companionAdult;

  /// No description provided for @companionAccept.
  ///
  /// In tr, this message translates to:
  /// **'Kabul et ve katıl'**
  String get companionAccept;

  /// No description provided for @companionDelete.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte hesabını sil'**
  String get companionDelete;

  /// No description provided for @companionDeleteBody.
  ///
  /// In tr, this message translates to:
  /// **'Adın, açtığın buluşmalar ve katılımların sunucudan silinir. Bu işlem geri alınamaz.'**
  String get companionDeleteBody;

  /// No description provided for @settingsTimes.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler'**
  String get settingsTimes;

  /// No description provided for @settingsLook.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsLook;

  /// No description provided for @methodTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesaplama yöntemi'**
  String get methodTitle;

  /// No description provided for @languageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get languageTitle;

  /// No description provided for @notifPaused.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get notifPaused;

  /// No description provided for @notifSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma zamanı ve sesi'**
  String get notifSubtitle;

  /// No description provided for @watchTitle.
  ///
  /// In tr, this message translates to:
  /// **'Akıllı saat'**
  String get watchTitle;

  /// No description provided for @watchChecking.
  ///
  /// In tr, this message translates to:
  /// **'Saat aranıyor…'**
  String get watchChecking;

  /// No description provided for @watchReady.
  ///
  /// In tr, this message translates to:
  /// **'Saatindeki Prayly bağlı'**
  String get watchReady;

  /// No description provided for @watchNoApp.
  ///
  /// In tr, this message translates to:
  /// **'Saat bağlı, Prayly yüklü değil'**
  String get watchNoApp;

  /// No description provided for @watchNone.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı saat yok'**
  String get watchNone;

  /// No description provided for @watchHint.
  ///
  /// In tr, this message translates to:
  /// **'Saatte Prayly kutucuğunu (tile) ve saat yüzü bileşenini ekleyebilir, kıble pusulasını açabilirsin.'**
  String get watchHint;

  /// No description provided for @watchSync.
  ///
  /// In tr, this message translates to:
  /// **'Vakitleri şimdi gönder'**
  String get watchSync;

  /// No description provided for @watchSynced.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler saate gönderildi'**
  String get watchSynced;

  /// No description provided for @watchCheckAgain.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden ara'**
  String get watchCheckAgain;

  /// No description provided for @privacyNote.
  ///
  /// In tr, this message translates to:
  /// **'Namaz kayıtların yalnızca bu telefonda durur. Cami ve şehir araması için yaklaşık konumun harita servisine gönderilir.'**
  String get privacyNote;

  /// No description provided for @photoFailed.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf eklenemedi'**
  String get photoFailed;

  /// No description provided for @changePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı değiştir'**
  String get changePhoto;

  /// No description provided for @addName.
  ///
  /// In tr, this message translates to:
  /// **'Adını ekle'**
  String get addName;

  /// No description provided for @editName.
  ///
  /// In tr, this message translates to:
  /// **'Adı düzenle'**
  String get editName;

  /// No description provided for @nameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adın'**
  String get nameLabel;

  /// No description provided for @notifEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Namaz bildirimleri'**
  String get notifEnabled;

  /// No description provided for @inPrayerMode.
  ///
  /// In tr, this message translates to:
  /// **'Namazdayım'**
  String get inPrayerMode;

  /// No description provided for @inPrayerHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu sessize alır, yaklaşan bildirimleri 5 dk geciktirir. Bitince kapat.'**
  String get inPrayerHint;

  /// No description provided for @notifAllPrayers.
  ///
  /// In tr, this message translates to:
  /// **'Tüm vakitler'**
  String get notifAllPrayers;

  /// No description provided for @notifPerPrayer.
  ///
  /// In tr, this message translates to:
  /// **'Vakte özel'**
  String get notifPerPrayer;

  /// No description provided for @notifSameAsAll.
  ///
  /// In tr, this message translates to:
  /// **'Tüm vakitlerle aynı'**
  String get notifSameAsAll;

  /// No description provided for @notifReset.
  ///
  /// In tr, this message translates to:
  /// **'Özel ayarı kaldır'**
  String get notifReset;

  /// No description provided for @onbWelcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Vaktini bil, düzenini kur'**
  String get onbWelcomeTitle;

  /// No description provided for @onbWelcomeBody.
  ///
  /// In tr, this message translates to:
  /// **'Namaz vakitleri, takip, yakın camiler ve kıble. Her kılınan vakit camide bir ışık yakar.'**
  String get onbWelcomeBody;

  /// No description provided for @onbPlaceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Neredesin?'**
  String get onbPlaceTitle;

  /// No description provided for @onbPlaceBody.
  ///
  /// In tr, this message translates to:
  /// **'Vakitler ve kıble bulunduğun yere göre hesaplanır.'**
  String get onbPlaceBody;

  /// No description provided for @onbNameTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sana nasıl seslenelim?'**
  String get onbNameTitle;

  /// No description provided for @onbNameBody.
  ///
  /// In tr, this message translates to:
  /// **'İstersen boş bırak. Adın yalnızca bu telefonda kalır.'**
  String get onbNameBody;

  /// No description provided for @onbStart.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onbStart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'de',
    'en',
    'es',
    'fr',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
