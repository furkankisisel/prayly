// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get navigationTracker => 'Takip';

  @override
  String get navigationQibla => 'Kıble';

  @override
  String get prayerTimesLoading => 'Yükleniyor';

  @override
  String get prayerTimesNoResults => 'Sonuç bulunamadı';

  @override
  String get prayerFajr => 'İmsak';

  @override
  String get prayerMorning => 'Sabah';

  @override
  String get prayerSunrise => 'Güneş';

  @override
  String get prayerDhuhr => 'Öğle';

  @override
  String get prayerAsr => 'İkindi';

  @override
  String get prayerMaghrib => 'Akşam';

  @override
  String get prayerIsha => 'Yatsı';

  @override
  String get trackerToday => 'Bugün';

  @override
  String get statusMakeup => 'Kaza';

  @override
  String get statusPrayed => 'Kıldım';

  @override
  String get statusCongregation => 'Cemaatle';

  @override
  String get qiblaRefresh => 'Yenile';

  @override
  String get profileThemeLight => 'Açık';

  @override
  String get profileThemeDark => 'Koyu';

  @override
  String get profileThemeAmoled => 'AMOLED';

  @override
  String get profileThemeSystem => 'Sistem';

  @override
  String get profileNotifications => 'Bildirimler';

  @override
  String get notificationSoundLabel => 'Bildirim Sesi';

  @override
  String get notificationPreTime => 'Vakit Öncesi Bildirim';

  @override
  String get notificationOnTime => 'Vaktinde bildirim';

  @override
  String get notificationToggleOff => 'Kapalı';

  @override
  String minutesShort(int minutes) {
    return '$minutes dk';
  }

  @override
  String get soundNameSystem => 'Telefonun sesi';

  @override
  String get soundNameSoftBell => 'Yumuşak Zil';

  @override
  String get soundNameSoftBellAlt => 'Yumuşak Zil (Alternatif)';

  @override
  String get soundNameShortAdhan => 'Sıcak 8-bit';

  @override
  String get soundNameNatureBell => 'Neşeli';

  @override
  String get soundNameGentleChime => 'Hafif';

  @override
  String get soundNameQanun => 'Kanun';

  @override
  String get soundNameSingle8 => 'Tek Nota 8-bit';

  @override
  String get soundNameTwoNoteA => 'İki Nota A';

  @override
  String get soundNameTwoNoteB => 'İki Nota B';

  @override
  String get soundNameSoftMix => 'Yumuşak Karışık';

  @override
  String get soundNameWarm8bitAlt => 'Sıcak 8-bit 2';

  @override
  String get soundNameClearSound => 'Net Uzun Ses';

  @override
  String get soundNameSystemAlarm => 'Sistem Alarmı';

  @override
  String get soundNameSystemNotification => 'Sistem Bildirimi';

  @override
  String get soundNameSystemRingtone => 'Sistem Zil Sesi';

  @override
  String notificationTitleOnTime(String prayerName) {
    return 'Vakit: $prayerName';
  }

  @override
  String notificationBodyOnTime(String time) {
    return 'Saat $time';
  }

  @override
  String notificationTitlePre(String prayerName) {
    return 'Yaklaşıyor: $prayerName';
  }

  @override
  String notificationBodyPre(int minutes) {
    return '$minutes dk kaldı';
  }

  @override
  String get dialogCancel => 'İptal';

  @override
  String get dialogSave => 'Kaydet';

  @override
  String get rarityBronze => 'Bronz';

  @override
  String get raritySilver => 'Gümüş';

  @override
  String get rarityGold => 'Altın';

  @override
  String get rarityDiamond => 'Elmas';

  @override
  String get backupTitle => 'Yedek';

  @override
  String get backupSave => 'Yedekle';

  @override
  String get backupSaveHint =>
      'Namaz kayıtların ve ayarların tek bir dosyaya yazılır';

  @override
  String get backupLoad => 'Yedeği yükle';

  @override
  String get backupLoadBody =>
      'Yedekteki kayıtlar ve ayarlar bu uygulamadakilerin yerine geçer. Uygulama yeniden başlar.';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get backupFailed => 'Dosya okunamadı ya da yazılamadı';

  @override
  String get backupWrongFile => 'Bu bir Prayly yedeği değil';

  @override
  String get soundEzanHint =>
      'Ezanın sonu: iki tekbir ve lâ ilâhe illallah. Beş vakit girdiğinde okunur. İmsak, güneş ve vakit öncesi bildirimlerde telefonun sesi çalar.';

  @override
  String get soundEzan => 'Ezan';

  @override
  String get soundEzanInfo => '30 sn';

  @override
  String get soundEzanShort => 'Ezan, sade okuyuş';

  @override
  String get soundEzanShortInfo => '14 sn';

  @override
  String get soundEzanBeyoglu => 'Beyoğlu, akşam ezanı';

  @override
  String get soundEzanBeyogluInfo => 'Sokaktan kayıt, 18 sn';

  @override
  String get soundEzanKalkan => 'Kalkan, akşam ezanı';

  @override
  String get soundEzanKalkanInfo => '16 sn';

  @override
  String get soundEzanKalkanYatsi => 'Kalkan, yatsı ezanı';

  @override
  String get soundEzanKalkanYatsiInfo => '37 sn';

  @override
  String get soundEzanAsim => 'Asim Javed';

  @override
  String get soundEzanAsimInfo => '34 sn';

  @override
  String get soundEzanKalkanSabah => 'Kalkan, sabah ezanı';

  @override
  String get soundEzanKalkanSabahInfo => '36 sn';

  @override
  String get soundEzanGocek => 'Göcek, sabah ezanı';

  @override
  String get soundEzanGocekInfo => '35 sn';

  @override
  String get soundEzanGocek2 => 'Göcek, sabah ezanı 2';

  @override
  String get soundEzanGocek2Info => 'Tekneden kayıt, 31 sn';

  @override
  String get soundEzanMardin => 'Mardin';

  @override
  String get soundEzanMardinInfo => '37 sn';

  @override
  String get soundGroupEzan => 'Ezan';

  @override
  String get soundNey => 'Ney';

  @override
  String get soundKanunMelody => 'Kanun ezgisi';

  @override
  String get soundUd => 'Ud';

  @override
  String get soundKalimba => 'Kalimba';

  @override
  String get soundBowl => 'Tas tınısı';

  @override
  String get soundGlass => 'Cam tınısı';

  @override
  String get soundChimes => 'Rüzgâr çanı';

  @override
  String get soundWater => 'Şadırvan';

  @override
  String get soundBirds => 'Seher kuşları';

  @override
  String get soundDrum => 'Ramazan davulu';

  @override
  String get soundPixelTune => 'Piksel ezgi';

  @override
  String get soundLongNey => 'Uzun ney';

  @override
  String get soundLongHint => 'Yaklaşık 20 saniye';

  @override
  String get soundGroupMelodies => 'Ezgiler';

  @override
  String get soundGroupBeeps => 'Kısa bipler';

  @override
  String get lookTitle => 'Görünüm';

  @override
  String get lookMode => 'Açık ya da koyu';

  @override
  String get lookPalette => 'Renk teması';

  @override
  String get lookHint =>
      'Seçtiğin renkler cami sahnesine ve telefon widget’larına da işler.';

  @override
  String get paletteKandil => 'Kandil';

  @override
  String get paletteCini => 'Çini';

  @override
  String get paletteZumrut => 'Zümrüt';

  @override
  String get paletteGul => 'Gül';

  @override
  String get paletteSafran => 'Safran';

  @override
  String get paletteMermer => 'Mermer';

  @override
  String xpProgress(int xp, int total) {
    return '$xp / $total XP';
  }

  @override
  String get buildTitle => 'Caminin yapımı';

  @override
  String get stageDone => 'Yapıldı';

  @override
  String get streakLabel => 'günlük seri';

  @override
  String get streakNone => 'Bugün beş vakti işaretle, serin başlasın.';

  @override
  String questsDone(int done, int total) {
    return '$done/$total tamam';
  }

  @override
  String badgesEarned(int done, int total) {
    return '$done/$total kazanıldı';
  }

  @override
  String badgeNext(String tier, int count) {
    return '$tier için $count kaldı';
  }

  @override
  String get badgeMaxed => 'En üst kademe';

  @override
  String get navToday => 'Bugün';

  @override
  String get navMosques => 'Camiler';

  @override
  String get navLevel => 'Seviye';

  @override
  String get logAction => 'İşaretle';

  @override
  String get prayerTarawih => 'Teravih';

  @override
  String get prayerEid => 'Bayram namazı';

  @override
  String get holyMevlid => 'Mevlid Kandili';

  @override
  String get holyRegaip => 'Regaip Kandili';

  @override
  String get holyMirac => 'Miraç Kandili';

  @override
  String get holyBerat => 'Berat Kandili';

  @override
  String get holyKadir => 'Kadir Gecesi';

  @override
  String get currentLocation => 'Konumun';

  @override
  String get locating => 'Konum bulunuyor…';

  @override
  String get useMyLocation => 'Konumumu kullan';

  @override
  String get locationFailed =>
      'Konum alınamadı. Konum iznini ve GPS’i kontrol et ya da şehrini ara.';

  @override
  String get searchCity => 'Şehir veya ilçe ara';

  @override
  String get searchOffline =>
      'Arama için internet gerekli. Bağlantını kontrol edip yeniden yaz.';

  @override
  String timeUntil(String prayer) {
    return '$prayer vaktine';
  }

  @override
  String get monthTitle => '30 günlük vakitler';

  @override
  String noticeLocation(String city) {
    return 'Konum alınamıyor. Vakitler $city için gösteriliyor.';
  }

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get retry => 'Yeniden dene';

  @override
  String noticeHolyNight(String night) {
    return 'Bu gece $night';
  }

  @override
  String kerahatSunrise(String time) {
    return 'Kerahat vakti: güneş doğuyor. $time sonrasında namaz kılabilirsin.';
  }

  @override
  String kerahatZenith(String time) {
    return 'Kerahat vakti: öğle $time ile giriyor, nafile için bekle.';
  }

  @override
  String kerahatSunset(String time) {
    return 'Kerahat vakti: güneş $time ile batıyor. Kılmadıysan ikindiyi geciktirme.';
  }

  @override
  String noticeYesterday(int count) {
    return 'Dünden $count vakit işaretlenmemiş.';
  }

  @override
  String get complete => 'Tamamla';

  @override
  String daysCount(int count) {
    return '$count gün';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get whereQuestion => 'Nerede kıldın?';

  @override
  String get howQuestion => 'Nasıl kıldın?';

  @override
  String get notAtMosque => 'Camide değil';

  @override
  String get otherMosque => 'Başka cami';

  @override
  String get unnamedMosque => 'İsimsiz cami';

  @override
  String get prayedHint => 'Vaktinde, tek başına';

  @override
  String get congregationHint => 'Vaktinde, cemaatle';

  @override
  String get makeupHint => 'Vakti çıktıktan sonra';

  @override
  String get deleteRecord => 'Kaydı sil';

  @override
  String get recordUpdated => 'Kayıt güncellendi';

  @override
  String xpGained(int xp) {
    return 'Allah kabul etsin. +$xp XP';
  }

  @override
  String xpAndBadge(int xp, String badge, String tier) {
    return '+$xp XP · Yeni rozet: $badge ($tier)';
  }

  @override
  String levelN(int level) {
    return 'Seviye $level';
  }

  @override
  String mosqueGrew(String part) {
    return 'Camine yeni bir bölüm eklendi: $part.';
  }

  @override
  String get levelUpBody => 'Allah kabul etsin. Devam ettikçe camin büyüyor.';

  @override
  String get continueLabel => 'Devam et';

  @override
  String get mosqueSearchOrName => 'Cami ara veya adını yaz';

  @override
  String useMosqueName(String name) {
    return '“$name” olarak kaydet';
  }

  @override
  String get visitedMosques => 'Gittiğin camiler';

  @override
  String get nearbyMosques => 'Yakın camiler';

  @override
  String get mosquesFailed =>
      'Camiler yüklenemedi. İnternet bağlantını kontrol et.';

  @override
  String get mosquesEmpty => '25 km içinde haritada kayıtlı cami bulunamadı.';

  @override
  String get qadaTitle => 'Kaza borcu';

  @override
  String get qadaNone => 'Kayıtlı kaza borcun yok';

  @override
  String qadaOwed(int count) {
    return '$count vakit kaldı';
  }

  @override
  String get qadaCardHint => 'Geçmiş borcunu gir, kıldıkça düş';

  @override
  String get qadaLeft => 'Kalan';

  @override
  String get qadaMadeUp => 'Kılınan';

  @override
  String qadaUnlogged(int count) {
    return 'Son 30 günde $count vakit işaretlenmemiş. Kılmadıysan aşağıdan borcuna ekle.';
  }

  @override
  String get qadaPrayedOne => 'Bir kaza kıldım';

  @override
  String get qadaCountLabel => 'Kaç vakit borcun var?';

  @override
  String get qadaEstimate => 'Gün sayısından hesapla';

  @override
  String get qadaEstimateLabel => 'Gün sayısı';

  @override
  String get qadaEstimateHelp =>
      'Kılmadığın gün sayısını yaz. Her vaktin borcuna bu kadar eklenir.';

  @override
  String get previousMonth => 'Önceki ay';

  @override
  String get nextMonth => 'Sonraki ay';

  @override
  String get excusedDay => 'Muaf gün';

  @override
  String get excusedHint => 'Serin bozulmaz, kaza borcu sayılmaz';

  @override
  String get notYet => 'Vakti girmedi';

  @override
  String get last30Days => 'Son 30 gün';

  @override
  String weakestPrayer(String prayer) {
    return 'En çok aksayan vakit: $prayer. Bu vakit için hatırlatma açmak iyi gelebilir.';
  }

  @override
  String xpToLevel(int xp, int level) {
    return 'Seviye $level için $xp XP';
  }

  @override
  String streakHint(int best) {
    return 'En uzun serin $best gün. Beş vakti tam her 7 günde bir kalkan kazanırsın; kalkan, kaçan bir günü karşılar.';
  }

  @override
  String shieldsCount(int count) {
    return '$count kalkan';
  }

  @override
  String get questsToday => 'Bugünün hedefleri';

  @override
  String get questsWeek => 'Bu haftanın hedefleri';

  @override
  String get badgesTitle => 'Rozetler';

  @override
  String get howXpWorks => 'XP nasıl kazanılır?';

  @override
  String plusXp(int xp) {
    return '+$xp XP';
  }

  @override
  String questOnTime(int count) {
    return '$count vakti zamanında kıl';
  }

  @override
  String get questMorning => 'Sabah namazını vaktinde kıl';

  @override
  String questCongregation(int count) {
    return '$count vakti cemaatle kıl';
  }

  @override
  String get questMosque => 'Bir vakti camide kıl';

  @override
  String get questWeekFriday => 'Cuma namazını cemaatle kıl';

  @override
  String questWeekFull(int count) {
    return '$count gün beş vakti tamamla';
  }

  @override
  String questWeekMorning(int count) {
    return '$count gün sabah namazına kalk';
  }

  @override
  String get questWeekActive => 'Her gün en az bir vakit işaretle';

  @override
  String get stage0 => 'Küçük mescit';

  @override
  String get stage1 => 'Ana kubbe';

  @override
  String get stage2 => 'İlk minare';

  @override
  String get stage3 => 'İkinci minare';

  @override
  String get stage4 => 'Yan kanatlar';

  @override
  String get stage5 => 'Servili bahçe';

  @override
  String get stage6 => 'Mahya ışıkları';

  @override
  String get stage7 => 'Dört minareli külliye';

  @override
  String get badgePrayers => 'İstikrar';

  @override
  String get badgePrayersDesc => 'Kılınan toplam vakit';

  @override
  String get badgeStreak => 'Kesintisiz';

  @override
  String get badgeStreakDesc => 'Üst üste beş vakti tam gün';

  @override
  String get badgeFullDays => 'Beş vakit';

  @override
  String get badgeFullDaysDesc => 'Beş vakti tamamlanan gün';

  @override
  String get badgeCongregation => 'Cemaat';

  @override
  String get badgeCongregationDesc => 'Cemaatle kılınan vakit';

  @override
  String get badgeMorning => 'Seher';

  @override
  String get badgeMorningDesc => 'Vaktinde kılınan sabah namazı';

  @override
  String get badgeMosques => 'Gezgin';

  @override
  String get badgeMosquesDesc => 'Namaz kılınan farklı cami';

  @override
  String get badgeRegular => 'Müdavim';

  @override
  String get badgeRegularDesc => 'Aynı camide kılınan vakit';

  @override
  String get badgeFriday => 'Cuma';

  @override
  String get badgeFridayDesc => 'Cemaatle kılınan cuma';

  @override
  String get badgeQada => 'Borcunu ödeyen';

  @override
  String get badgeQadaDesc => 'Kılınan kaza';

  @override
  String get badgeTarawih => 'Ramazan gecesi';

  @override
  String get badgeTarawihDesc => 'Kılınan teravih';

  @override
  String get badgeLocked => 'Henüz yok';

  @override
  String get xpHome => 'Vaktinde, tek başına';

  @override
  String get xpMosqueAlone => 'Camide, tek başına';

  @override
  String get xpCongregation => 'Cemaatle';

  @override
  String get xpMosqueCongregation => 'Camide cemaatle';

  @override
  String get xpQada => 'Kaza';

  @override
  String get xpNewMosque => 'Yeni bir cami';

  @override
  String get xpFullDay => 'Beş vakti tamamlanan gün';

  @override
  String get gameIntent =>
      'Puanlar yalnızca düzenini görmen için. Kimseyle paylaşılmaz, sıralama yoktur.';

  @override
  String qiblaNoSensor(int deg) {
    return 'Bu cihazda pusula yok. Kıble kuzeyden saat yönünde $deg°.';
  }

  @override
  String get qiblaStarting => 'Pusula başlatılıyor…';

  @override
  String get qiblaFacing => 'Kıbleye dönüksün';

  @override
  String qiblaRight(int deg) {
    return '$deg° sağa dön';
  }

  @override
  String qiblaLeft(int deg) {
    return '$deg° sola dön';
  }

  @override
  String get qiblaCalibrate =>
      'Pusula kararsız. Telefonu havada 8 çizerek oynat, metal ve mıknatıstan uzak dur.';

  @override
  String qiblaFacts(String deg, int km) {
    return 'Kıble $deg° · Kâbe’ye $km km';
  }

  @override
  String get compassN => 'K';

  @override
  String get compassE => 'D';

  @override
  String get compassS => 'G';

  @override
  String get compassW => 'B';

  @override
  String mosquesCityCenter(String city) {
    return 'Uzaklıklar $city merkezine göre.';
  }

  @override
  String showAll(int count) {
    return '$count caminin tümünü göster';
  }

  @override
  String reachWalk(int min) {
    return 'Yürüyerek $min dk';
  }

  @override
  String reachLeaveIn(int min, String prayer) {
    return '$prayer için en geç $min dk sonra çık';
  }

  @override
  String reachNow(String prayer) {
    return '$prayer için şimdi çık';
  }

  @override
  String reachLate(String prayer, int min) {
    return 'Yürürsen $prayer vaktinden $min dk sonra varırsın';
  }

  @override
  String get directions => 'Yol tarifi';

  @override
  String get cantOpenMaps => 'Harita uygulaması açılamadı';

  @override
  String prayedHere(int count) {
    return 'Burada $count vakit kıldın.';
  }

  @override
  String loggedHere(String prayer) {
    return '$prayer namazını burada kıldım';
  }

  @override
  String get goTogether => 'Birlikte gidelim';

  @override
  String get spotGate => 'Ana kapı';

  @override
  String get spotFountain => 'Şadırvan';

  @override
  String get spotCourtyard => 'Avlu';

  @override
  String get signalOnMyWay => 'Yoldayım';

  @override
  String get signalLate => '5 dk gecikeceğim';

  @override
  String get signalHere => 'Geldim';

  @override
  String get signalCantCome => 'Gelemiyorum';

  @override
  String get signalTea => 'Sonra çay içelim';

  @override
  String get errorNetwork =>
      'Bağlantı kurulamadı. İnternetini kontrol edip yeniden dene.';

  @override
  String get errorPlanGone => 'Bu buluşma artık yok.';

  @override
  String get errorPlanFull => 'Bu buluşma doldu (en çok 12 kişi).';

  @override
  String get errorBadTime =>
      'Buluşma saati geçmiş. Daha kısa bir süre veya sonraki vakti seç.';

  @override
  String get errorTooManyPlans => 'Aynı anda en çok 5 buluşma açabilirsin.';

  @override
  String get errorSuspended => 'Hesabın bildirimler nedeniyle incelemede.';

  @override
  String get errorServer =>
      'Sunucu isteği tamamlayamadı. Biraz sonra yeniden dene.';

  @override
  String get tomorrow => 'Yarın';

  @override
  String inviteText(
    String day,
    String prayer,
    String mosque,
    String time,
    String spot,
    String link,
  ) {
    return '$day $prayer namazına birlikte gidelim mi?\nCami: $mosque\nSaat $time, buluşma yeri: $spot\n$link';
  }

  @override
  String get planPublished => 'Buluşma açıldı. Katılanlar aşağıda görünecek.';

  @override
  String get planWhichPrayer => 'Hangi vakit?';

  @override
  String get planHowEarly => 'Ne kadar önce buluşalım?';

  @override
  String get planWhere => 'Camide nerede?';

  @override
  String minutesBefore(int min) {
    return '$min dk önce';
  }

  @override
  String planSummary(String time, String spot) {
    return 'Saat $time, $spot';
  }

  @override
  String get inviteFriends => 'Tanıdıklarını davet et';

  @override
  String get openToCommunity => 'Aynı camiye gidenlere aç';

  @override
  String get companionTitle => 'Birlikte gidelim';

  @override
  String get companionNotReady =>
      'Bir camiye dokunup “Birlikte gidelim” ile tanıdıklarını davet edebilirsin. Aynı camiye giden yeni kişilerle tanışma bölümü, topluluk sunucusu kurulunca açılacak.';

  @override
  String get companionIntro =>
      'Aynı camiye giden kişilerle namaza birlikte gitmek için buluşma aç ya da açılmış birine katıl.';

  @override
  String get companionJoin => 'Birlikte’ye katıl';

  @override
  String get companionEmpty =>
      'Yakınında açık buluşma yok. Bir camiye dokunup ilkini sen aç.';

  @override
  String planLine(String day, String prayer, String time, String spot) {
    return '$day $prayer · saat $time · $spot';
  }

  @override
  String hostName(String name) {
    return '$name (açan)';
  }

  @override
  String get planCancel => 'Buluşmayı iptal et';

  @override
  String get planLeave => 'Ayrıl';

  @override
  String get planJoin => 'Katıl';

  @override
  String get reportTitle => 'Engelle ve bildir';

  @override
  String reportBody(String name) {
    return '$name ile birbirinizi artık görmezsiniz ve hesabı incelemeye alınır.';
  }

  @override
  String get reportAction => 'Engelle';

  @override
  String get companionRules =>
      'Yalnızca ilk adın, açtığın buluşmalar ve seçtiğin hazır mesajlar görünür. Konumun ve namaz kayıtların kimseye gösterilmez; yakındaki buluşmaları bulmak için sunucuya yaklaşık konumun (1 km) gider. Buluşma yeri her zaman caminin kendisidir.';

  @override
  String get companionName => 'Görünen ad';

  @override
  String get companionNameHelp => 'Soyadını yazma';

  @override
  String get circleMen => 'Erkekler';

  @override
  String get circleWomen => 'Kadınlar';

  @override
  String get circleHelp =>
      'Yalnızca seçtiğin gruptakiler seni görür. Sonradan değişmez.';

  @override
  String get companionAdult => '18 yaşından büyüğüm';

  @override
  String get companionAccept => 'Kabul et ve katıl';

  @override
  String get companionDelete => 'Birlikte hesabını sil';

  @override
  String get companionDeleteBody =>
      'Adın, açtığın buluşmalar ve katılımların sunucudan silinir. Bu işlem geri alınamaz.';

  @override
  String get settingsTimes => 'Vakitler';

  @override
  String get settingsLook => 'Görünüm';

  @override
  String get methodTitle => 'Hesaplama yöntemi';

  @override
  String get languageTitle => 'Dil';

  @override
  String get notifPaused => 'Kapalı';

  @override
  String get notifSubtitle => 'Hatırlatma zamanı ve sesi';

  @override
  String get watchTitle => 'Akıllı saat';

  @override
  String get watchChecking => 'Saat aranıyor…';

  @override
  String get watchReady => 'Saatindeki Prayly bağlı';

  @override
  String get watchNoApp => 'Saat bağlı, Prayly yüklü değil';

  @override
  String get watchNone => 'Bağlı saat yok';

  @override
  String get watchHint =>
      'Saatte Prayly kutucuğunu (tile) ve saat yüzü bileşenini ekleyebilir, kıble pusulasını açabilirsin.';

  @override
  String get watchSync => 'Vakitleri şimdi gönder';

  @override
  String get watchSynced => 'Vakitler saate gönderildi';

  @override
  String get watchCheckAgain => 'Yeniden ara';

  @override
  String get privacyNote =>
      'Namaz kayıtların yalnızca bu telefonda durur. Cami ve şehir araması için yaklaşık konumun harita servisine gönderilir.';

  @override
  String get photoFailed => 'Fotoğraf eklenemedi';

  @override
  String get changePhoto => 'Fotoğrafı değiştir';

  @override
  String get addName => 'Adını ekle';

  @override
  String get editName => 'Adı düzenle';

  @override
  String get nameLabel => 'Adın';

  @override
  String get notifEnabled => 'Namaz bildirimleri';

  @override
  String get inPrayerMode => 'Namazdayım';

  @override
  String get inPrayerHint =>
      'Telefonu sessize alır, yaklaşan bildirimleri 5 dk geciktirir. Bitince kapat.';

  @override
  String get notifAllPrayers => 'Tüm vakitler';

  @override
  String get notifPerPrayer => 'Vakte özel';

  @override
  String get notifSameAsAll => 'Tüm vakitlerle aynı';

  @override
  String get notifReset => 'Özel ayarı kaldır';

  @override
  String get onbWelcomeTitle => 'Vaktini bil, düzenini kur';

  @override
  String get onbWelcomeBody =>
      'Namaz vakitleri, takip, yakın camiler ve kıble. Her kılınan vakit camide bir ışık yakar.';

  @override
  String get onbPlaceTitle => 'Neredesin?';

  @override
  String get onbPlaceBody =>
      'Vakitler ve kıble bulunduğun yere göre hesaplanır.';

  @override
  String get onbNameTitle => 'Sana nasıl seslenelim?';

  @override
  String get onbNameBody =>
      'İstersen boş bırak. Adın yalnızca bu telefonda kalır.';

  @override
  String get onbStart => 'Başla';
}
