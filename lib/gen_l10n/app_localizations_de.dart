// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navigationTracker => 'Tracker';

  @override
  String get navigationQibla => 'Qibla';

  @override
  String get prayerTimesLoading => 'Wird geladen';

  @override
  String get prayerTimesNoResults => 'Keine Ergebnisse gefunden';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerMorning => 'Morgengebet';

  @override
  String get prayerSunrise => 'Sonnenaufgang';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get trackerToday => 'Heute';

  @override
  String get statusMakeup => 'Makeup';

  @override
  String get statusPrayed => 'Prayed';

  @override
  String get statusCongregation => 'Congregation';

  @override
  String get qiblaRefresh => 'Refresh';

  @override
  String get profileThemeLight => 'Light';

  @override
  String get profileThemeDark => 'Dark';

  @override
  String get profileThemeAmoled => 'AMOLED';

  @override
  String get profileThemeSystem => 'System';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get notificationSoundLabel => 'Notification Sound';

  @override
  String get notificationPreTime => 'Pre-time Notification';

  @override
  String get notificationOnTime => 'On-time notification';

  @override
  String get notificationToggleOff => 'Off';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get soundNameSystem => 'System Default';

  @override
  String get soundNameSoftBell => 'Soft Bell';

  @override
  String get soundNameSoftBellAlt => 'Soft Bell (Alt)';

  @override
  String get soundNameShortAdhan => 'Short Adhan';

  @override
  String get soundNameNatureBell => 'Nature Bell';

  @override
  String get soundNameGentleChime => 'Gentle Chime';

  @override
  String get soundNameQanun => 'Qanun / Str';

  @override
  String get soundNameSingle8 => 'Single 8-bit';

  @override
  String get soundNameTwoNoteA => 'Two Note A';

  @override
  String get soundNameTwoNoteB => 'Two Note B';

  @override
  String get soundNameSoftMix => 'Soft Mix';

  @override
  String get soundNameWarm8bitAlt => 'Warm 8-bit (Alt)';

  @override
  String get soundNameClearSound => 'Clear Sound';

  @override
  String get soundNameSystemAlarm => 'System Alarm';

  @override
  String get soundNameSystemNotification => 'System Notification';

  @override
  String get soundNameSystemRingtone => 'System Ringtone';

  @override
  String notificationTitleOnTime(String prayerName) {
    return 'Prayer: $prayerName';
  }

  @override
  String notificationBodyOnTime(String time) {
    return 'Time $time';
  }

  @override
  String notificationTitlePre(String prayerName) {
    return 'Upcoming: $prayerName';
  }

  @override
  String notificationBodyPre(int minutes) {
    return '$minutes min left';
  }

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get dialogSave => 'Save';

  @override
  String get rarityBronze => 'Bronze';

  @override
  String get raritySilver => 'Silver';

  @override
  String get rarityGold => 'Gold';

  @override
  String get rarityDiamond => 'Diamond';

  @override
  String get backupTitle => 'Backup';

  @override
  String get backupSave => 'Save a backup';

  @override
  String get backupSaveHint => 'Your prayer log and settings in one file';

  @override
  String get backupLoad => 'Load a backup';

  @override
  String get backupLoadBody =>
      'The log and settings in the backup replace those in this app. The app restarts.';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupFailed => 'The file could not be read or written';

  @override
  String get backupWrongFile => 'This is not a Prayly backup';

  @override
  String get soundEzanHint =>
      'The end of the adhan. Plays when one of the five prayers begins. Dawn limit, sunrise and early reminders use the phone’s own sound.';

  @override
  String get soundEzan => 'Adhan';

  @override
  String get soundEzanInfo => '30 s';

  @override
  String get soundEzanShort => 'Adhan, plain voice';

  @override
  String get soundEzanShortInfo => '14 s';

  @override
  String get soundEzanBeyoglu => 'Beyoğlu, evening';

  @override
  String get soundEzanBeyogluInfo => 'Recorded in the street, 18 s';

  @override
  String get soundEzanKalkan => 'Kalkan, evening';

  @override
  String get soundEzanKalkanInfo => '16 s';

  @override
  String get soundEzanKalkanYatsi => 'Kalkan, night';

  @override
  String get soundEzanKalkanYatsiInfo => '37 s';

  @override
  String get soundEzanAsim => 'Asim Javed';

  @override
  String get soundEzanAsimInfo => '34 s';

  @override
  String get soundEzanKalkanSabah => 'Kalkan, dawn';

  @override
  String get soundEzanKalkanSabahInfo => '36 s';

  @override
  String get soundEzanGocek => 'Göcek, dawn';

  @override
  String get soundEzanGocekInfo => '35 s';

  @override
  String get soundEzanGocek2 => 'Göcek, dawn 2';

  @override
  String get soundEzanGocek2Info => 'Recorded from a boat, 31 s';

  @override
  String get soundEzanMardin => 'Mardin';

  @override
  String get soundEzanMardinInfo => '37 s';

  @override
  String get soundGroupEzan => 'Call to prayer';

  @override
  String get soundNey => 'Ney flute';

  @override
  String get soundKanunMelody => 'Qanun melody';

  @override
  String get soundUd => 'Oud';

  @override
  String get soundKalimba => 'Kalimba';

  @override
  String get soundBowl => 'Singing bowl';

  @override
  String get soundGlass => 'Glass chime';

  @override
  String get soundChimes => 'Wind chimes';

  @override
  String get soundWater => 'Fountain drops';

  @override
  String get soundBirds => 'Dawn birds';

  @override
  String get soundDrum => 'Ramadan drum';

  @override
  String get soundPixelTune => 'Pixel tune';

  @override
  String get soundLongNey => 'Long ney';

  @override
  String get soundLongHint => 'About 20 seconds';

  @override
  String get soundGroupMelodies => 'Melodies';

  @override
  String get soundGroupBeeps => 'Short beeps';

  @override
  String get lookTitle => 'Appearance';

  @override
  String get lookMode => 'Light or dark';

  @override
  String get lookPalette => 'Colour theme';

  @override
  String get lookHint =>
      'The colours also reach the mosque scene and the phone widgets.';

  @override
  String get paletteKandil => 'Lantern';

  @override
  String get paletteCini => 'Iznik tile';

  @override
  String get paletteZumrut => 'Emerald';

  @override
  String get paletteGul => 'Rose';

  @override
  String get paletteSafran => 'Saffron';

  @override
  String get paletteMermer => 'Marble';

  @override
  String xpProgress(int xp, int total) {
    return '$xp / $total XP';
  }

  @override
  String get buildTitle => 'Building your mosque';

  @override
  String get stageDone => 'Built';

  @override
  String get streakLabel => 'day streak';

  @override
  String get streakNone => 'Log all five prayers today to start a streak.';

  @override
  String questsDone(int done, int total) {
    return '$done/$total done';
  }

  @override
  String badgesEarned(int done, int total) {
    return '$done/$total earned';
  }

  @override
  String badgeNext(String tier, int count) {
    return '$count more for $tier';
  }

  @override
  String get badgeMaxed => 'Top tier reached';

  @override
  String get navToday => 'Today';

  @override
  String get navMosques => 'Mosques';

  @override
  String get navLevel => 'Level';

  @override
  String get logAction => 'Log';

  @override
  String get prayerTarawih => 'Tarawih';

  @override
  String get prayerEid => 'Eid prayer';

  @override
  String get holyMevlid => 'Mawlid';

  @override
  String get holyRegaip => 'Laylat al-Raghaib';

  @override
  String get holyMirac => 'Laylat al-Miraj';

  @override
  String get holyBerat => 'Laylat al-Baraah';

  @override
  String get holyKadir => 'Laylat al-Qadr';

  @override
  String get currentLocation => 'Your location';

  @override
  String get locating => 'Finding your location…';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get locationFailed =>
      'Could not get your location. Check the permission and GPS, or search for your city.';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get searchOffline =>
      'Searching needs the internet. Check your connection and type again.';

  @override
  String timeUntil(String prayer) {
    return 'Until $prayer';
  }

  @override
  String get monthTitle => '30-day timetable';

  @override
  String noticeLocation(String city) {
    return 'Location unavailable. Showing times for $city.';
  }

  @override
  String get openSettings => 'Open settings';

  @override
  String get retry => 'Try again';

  @override
  String noticeHolyNight(String night) {
    return 'Tonight is $night';
  }

  @override
  String kerahatSunrise(String time) {
    return 'Disliked time: the sun is rising. You can pray after $time.';
  }

  @override
  String kerahatZenith(String time) {
    return 'Disliked time: Dhuhr starts at $time; hold voluntary prayers until then.';
  }

  @override
  String kerahatSunset(String time) {
    return 'Disliked time: the sun sets at $time. If you have not prayed Asr, do it now.';
  }

  @override
  String noticeYesterday(int count) {
    return '$count prayers from yesterday are not logged.';
  }

  @override
  String get complete => 'Fill in';

  @override
  String daysCount(int count) {
    return '$count days';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get whereQuestion => 'Where did you pray?';

  @override
  String get howQuestion => 'How did you pray?';

  @override
  String get notAtMosque => 'Not at a mosque';

  @override
  String get otherMosque => 'Another mosque';

  @override
  String get unnamedMosque => 'Unnamed mosque';

  @override
  String get prayedHint => 'On time, alone';

  @override
  String get congregationHint => 'On time, in congregation';

  @override
  String get makeupHint => 'After its time had passed';

  @override
  String get deleteRecord => 'Delete record';

  @override
  String get recordUpdated => 'Record updated';

  @override
  String xpGained(int xp) {
    return 'May it be accepted. +$xp XP';
  }

  @override
  String xpAndBadge(int xp, String badge, String tier) {
    return '+$xp XP · New badge: $badge ($tier)';
  }

  @override
  String levelN(int level) {
    return 'Level $level';
  }

  @override
  String mosqueGrew(String part) {
    return 'Your mosque has a new part: $part.';
  }

  @override
  String get levelUpBody =>
      'May it be accepted. Your mosque grows as you keep going.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get mosqueSearchOrName => 'Search or type a mosque name';

  @override
  String useMosqueName(String name) {
    return 'Save as “$name”';
  }

  @override
  String get visitedMosques => 'Mosques you visited';

  @override
  String get nearbyMosques => 'Nearby mosques';

  @override
  String get mosquesFailed =>
      'Could not load mosques. Check your internet connection.';

  @override
  String get mosquesEmpty => 'No mosque on the map within 25 km.';

  @override
  String get qadaTitle => 'Make-up prayers';

  @override
  String get qadaNone => 'No make-up prayers recorded';

  @override
  String qadaOwed(int count) {
    return '$count prayers left';
  }

  @override
  String get qadaCardHint => 'Enter what you owe, count it down as you pray';

  @override
  String get qadaLeft => 'Left';

  @override
  String get qadaMadeUp => 'Made up';

  @override
  String qadaUnlogged(int count) {
    return '$count prayers were not logged in the last 30 days. If you missed them, add them below.';
  }

  @override
  String get qadaPrayedOne => 'Made one up';

  @override
  String get qadaCountLabel => 'How many do you owe?';

  @override
  String get qadaEstimate => 'Calculate from days';

  @override
  String get qadaEstimateLabel => 'Number of days';

  @override
  String get qadaEstimateHelp =>
      'Enter how many days you missed. That many is added to each prayer.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get excusedDay => 'Excused day';

  @override
  String get excusedHint => 'Keeps your streak and adds no debt';

  @override
  String get notYet => 'Not yet';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String weakestPrayer(String prayer) {
    return '$prayer is the one you miss most. A reminder before it may help.';
  }

  @override
  String xpToLevel(int xp, int level) {
    return '$xp XP to level $level';
  }

  @override
  String streakHint(int best) {
    return 'Your best is $best days. Every 7 full days earn a shield, which covers one missed day.';
  }

  @override
  String shieldsCount(int count) {
    return '$count shields';
  }

  @override
  String get questsToday => 'Today’s goals';

  @override
  String get questsWeek => 'This week’s goals';

  @override
  String get badgesTitle => 'Badges';

  @override
  String get howXpWorks => 'How XP works';

  @override
  String plusXp(int xp) {
    return '+$xp XP';
  }

  @override
  String questOnTime(int count) {
    return 'Pray $count prayers on time';
  }

  @override
  String get questMorning => 'Pray Fajr on time';

  @override
  String questCongregation(int count) {
    return 'Pray $count in congregation';
  }

  @override
  String get questMosque => 'Pray once at a mosque';

  @override
  String get questWeekFriday => 'Pray Friday in congregation';

  @override
  String questWeekFull(int count) {
    return 'Complete all five on $count days';
  }

  @override
  String questWeekMorning(int count) {
    return 'Pray Fajr on time on $count days';
  }

  @override
  String get questWeekActive => 'Log at least one prayer every day';

  @override
  String get stage0 => 'Small prayer room';

  @override
  String get stage1 => 'Main dome';

  @override
  String get stage2 => 'First minaret';

  @override
  String get stage3 => 'Second minaret';

  @override
  String get stage4 => 'Side wings';

  @override
  String get stage5 => 'Cypress garden';

  @override
  String get stage6 => 'Mahya lights';

  @override
  String get stage7 => 'Four-minaret complex';

  @override
  String get badgePrayers => 'Steadfast';

  @override
  String get badgePrayersDesc => 'Total prayers';

  @override
  String get badgeStreak => 'Unbroken';

  @override
  String get badgeStreakDesc => 'Full days in a row';

  @override
  String get badgeFullDays => 'Five a day';

  @override
  String get badgeFullDaysDesc => 'Days with all five prayers';

  @override
  String get badgeCongregation => 'Congregation';

  @override
  String get badgeCongregationDesc => 'Prayers in congregation';

  @override
  String get badgeMorning => 'Early riser';

  @override
  String get badgeMorningDesc => 'Fajr prayers on time';

  @override
  String get badgeMosques => 'Explorer';

  @override
  String get badgeMosquesDesc => 'Different mosques prayed in';

  @override
  String get badgeRegular => 'Regular';

  @override
  String get badgeRegularDesc => 'Prayers at the same mosque';

  @override
  String get badgeFriday => 'Friday';

  @override
  String get badgeFridayDesc => 'Friday prayers';

  @override
  String get badgeQada => 'Debt payer';

  @override
  String get badgeQadaDesc => 'Prayers made up';

  @override
  String get badgeTarawih => 'Ramadan nights';

  @override
  String get badgeTarawihDesc => 'Tarawih prayers';

  @override
  String get badgeLocked => 'Not yet';

  @override
  String get xpHome => 'On time, alone';

  @override
  String get xpMosqueAlone => 'At a mosque, alone';

  @override
  String get xpCongregation => 'In congregation';

  @override
  String get xpMosqueCongregation => 'In congregation at a mosque';

  @override
  String get xpQada => 'Made up';

  @override
  String get xpNewMosque => 'A new mosque';

  @override
  String get xpFullDay => 'A day with all five';

  @override
  String get gameIntent =>
      'Points only help you see your own rhythm. They are never shared or ranked.';

  @override
  String qiblaNoSensor(int deg) {
    return 'No compass on this device. The qibla is $deg° clockwise from north.';
  }

  @override
  String get qiblaStarting => 'Starting the compass…';

  @override
  String get qiblaFacing => 'You are facing the qibla';

  @override
  String qiblaRight(int deg) {
    return 'Turn $deg° right';
  }

  @override
  String qiblaLeft(int deg) {
    return 'Turn $deg° left';
  }

  @override
  String get qiblaCalibrate =>
      'The compass is unsteady. Move the phone in a figure of eight, away from metal and magnets.';

  @override
  String qiblaFacts(String deg, int km) {
    return 'Qibla $deg° · $km km to the Kaaba';
  }

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'W';

  @override
  String mosquesCityCenter(String city) {
    return 'Distances are from the centre of $city.';
  }

  @override
  String showAll(int count) {
    return 'Show all $count mosques';
  }

  @override
  String reachWalk(int min) {
    return '$min min walk';
  }

  @override
  String reachLeaveIn(int min, String prayer) {
    return 'Leave within $min min for $prayer';
  }

  @override
  String reachNow(String prayer) {
    return 'Leave now for $prayer';
  }

  @override
  String reachLate(String prayer, int min) {
    return 'On foot you arrive $min min after $prayer';
  }

  @override
  String get directions => 'Directions';

  @override
  String get cantOpenMaps => 'Could not open a maps app';

  @override
  String prayedHere(int count) {
    return 'You have prayed here $count times.';
  }

  @override
  String loggedHere(String prayer) {
    return 'I prayed $prayer here';
  }

  @override
  String get goTogether => 'Go together';

  @override
  String get spotGate => 'Main gate';

  @override
  String get spotFountain => 'Ablution fountain';

  @override
  String get spotCourtyard => 'Courtyard';

  @override
  String get signalOnMyWay => 'On my way';

  @override
  String get signalLate => '5 min late';

  @override
  String get signalHere => 'I’m here';

  @override
  String get signalCantCome => 'Can’t make it';

  @override
  String get signalTea => 'Tea afterwards?';

  @override
  String get errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get errorPlanGone => 'This meet-up no longer exists.';

  @override
  String get errorPlanFull => 'This meet-up is full (12 people at most).';

  @override
  String get errorBadTime =>
      'That meeting time has passed. Pick a shorter lead time or the next prayer.';

  @override
  String get errorTooManyPlans => 'You can have at most 5 open meet-ups.';

  @override
  String get errorSuspended => 'Your account is under review after reports.';

  @override
  String get errorServer =>
      'The server could not complete this. Try again shortly.';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String inviteText(
    String day,
    String prayer,
    String mosque,
    String time,
    String spot,
    String link,
  ) {
    return 'Shall we go to prayer together? $prayer, $day.\nMosque: $mosque\nMeet at $time, $spot\n$link';
  }

  @override
  String get planPublished => 'Meet-up is open. People who join appear below.';

  @override
  String get planWhichPrayer => 'Which prayer?';

  @override
  String get planHowEarly => 'How early?';

  @override
  String get planWhere => 'Where at the mosque?';

  @override
  String minutesBefore(int min) {
    return '$min min before';
  }

  @override
  String planSummary(String time, String spot) {
    return '$time, $spot';
  }

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get openToCommunity => 'Open to others at this mosque';

  @override
  String get companionTitle => 'Going together';

  @override
  String get companionNotReady =>
      'Tap a mosque and choose “Go together” to invite friends. Meeting new people from the same mosque opens once the community server is set up.';

  @override
  String get companionIntro =>
      'Open or join a meet-up and walk to prayer with people who go to the same mosque.';

  @override
  String get companionJoin => 'Join Together';

  @override
  String get companionEmpty =>
      'No open meet-ups nearby. Tap a mosque and open the first one.';

  @override
  String planLine(String day, String prayer, String time, String spot) {
    return '$day $prayer · $time · $spot';
  }

  @override
  String hostName(String name) {
    return '$name (host)';
  }

  @override
  String get planCancel => 'Cancel meet-up';

  @override
  String get planLeave => 'Leave';

  @override
  String get planJoin => 'Join';

  @override
  String get reportTitle => 'Block and report';

  @override
  String reportBody(String name) {
    return 'You and $name will no longer see each other, and the account is sent for review.';
  }

  @override
  String get reportAction => 'Block';

  @override
  String get companionRules =>
      'Others see only your first name, your meet-ups and the preset messages you pick. Nobody sees your location or prayer log; only an approximate position (1 km) is sent to the server to find meet-ups nearby. You always meet at the mosque itself.';

  @override
  String get companionName => 'Display name';

  @override
  String get companionNameHelp => 'Leave out your surname';

  @override
  String get circleMen => 'Men';

  @override
  String get circleWomen => 'Women';

  @override
  String get circleHelp =>
      'Only people in the same group see you. This cannot be changed later.';

  @override
  String get companionAdult => 'I am over 18';

  @override
  String get companionAccept => 'Agree and join';

  @override
  String get companionDelete => 'Delete Together account';

  @override
  String get companionDeleteBody =>
      'Your name, meet-ups and sign-ups are removed from the server. This cannot be undone.';

  @override
  String get settingsTimes => 'Prayer times';

  @override
  String get settingsLook => 'Appearance';

  @override
  String get methodTitle => 'Calculation method';

  @override
  String get languageTitle => 'Language';

  @override
  String get notifPaused => 'Off';

  @override
  String get notifSubtitle => 'Reminder time and sound';

  @override
  String get watchTitle => 'Watch';

  @override
  String get watchChecking => 'Looking for a watch…';

  @override
  String get watchReady => 'Prayly is on your watch';

  @override
  String get watchNoApp => 'Watch connected, Prayly not installed';

  @override
  String get watchNone => 'No watch connected';

  @override
  String get watchHint =>
      'On the watch you can add the Prayly tile and watch-face complication, and open the qibla compass.';

  @override
  String get watchSync => 'Send times now';

  @override
  String get watchSynced => 'Times sent to the watch';

  @override
  String get watchCheckAgain => 'Look again';

  @override
  String get privacyNote =>
      'Your prayer log stays on this phone. Mosque and city search send an approximate location to the map service.';

  @override
  String get photoFailed => 'Could not add the photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get addName => 'Add your name';

  @override
  String get editName => 'Edit name';

  @override
  String get nameLabel => 'Your name';

  @override
  String get notifEnabled => 'Prayer notifications';

  @override
  String get inPrayerMode => 'In prayer';

  @override
  String get inPrayerHint =>
      'Silences the phone and delays upcoming alerts by 5 min. Turn off when done.';

  @override
  String get notifAllPrayers => 'All prayers';

  @override
  String get notifPerPrayer => 'Per prayer';

  @override
  String get notifSameAsAll => 'Same as all prayers';

  @override
  String get notifReset => 'Remove custom setting';

  @override
  String get onbWelcomeTitle => 'Know the time, keep the rhythm';

  @override
  String get onbWelcomeBody =>
      'Prayer times, tracking, nearby mosques and qibla. Every prayer lights a window in your mosque.';

  @override
  String get onbPlaceTitle => 'Where are you?';

  @override
  String get onbPlaceBody =>
      'Times and qibla are calculated for your location.';

  @override
  String get onbNameTitle => 'What should we call you?';

  @override
  String get onbNameBody => 'You can leave this empty. It stays on this phone.';

  @override
  String get onbStart => 'Start';
}
