/// A single prayer moment.
///
/// [time] is the real instant (in device-local time) and drives countdowns and
/// alarms. [clock] is the wall-clock label at the *selected place*, so a user
/// in Ankara looking at Berlin sees Berlin's own 24h times.
class PrayerTime {
  final String name;
  final DateTime time;
  final String clock;

  PrayerTime(this.name, this.time, {String? clock})
    : clock = clock ?? _hhmm(time);

  static String _hhmm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Canonical ids. They are Turkish because existing records are stored that way.
abstract final class PrayerNames {
  static const imsak = 'İmsak';
  static const sabah = 'Sabah';
  static const gunes = 'Güneş';
  static const ogle = 'Öğle';
  static const ikindi = 'İkindi';
  static const aksam = 'Akşam';
  static const yatsi = 'Yatsı';
  static const teravih = 'Teravih';
  static const bayram = 'Bayram';

  /// The five obligatory prayers, in order.
  static const fard = [sabah, ogle, ikindi, aksam, yatsi];
}
