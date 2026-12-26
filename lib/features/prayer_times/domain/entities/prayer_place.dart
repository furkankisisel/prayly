import 'dart:math' as math;

/// Where prayer times, qibla and mosque search are calculated for.
class PrayerPlace {
  final double lat;
  final double lon;

  /// Human label, e.g. "Gölbaşı" or "Berlin". Null until resolved.
  final String? city;
  final String? country;

  /// IANA zone for a manually picked city; null means "use the device clock".
  final String? timezone;

  /// True when the place follows the device GPS.
  final bool isGps;

  const PrayerPlace({
    required this.lat,
    required this.lon,
    this.city,
    this.country,
    this.timezone,
    this.isGps = false,
  });

  static const istanbul = PrayerPlace(
    lat: 41.0082,
    lon: 28.9784,
    city: 'İstanbul',
    country: 'Türkiye',
    timezone: 'Europe/Istanbul',
  );

  static const _kaabaLat = 21.422487;
  static const _kaabaLon = 39.826206;

  /// Great-circle initial bearing to the Kaaba, degrees from true north.
  double get qiblaBearing {
    final p1 = lat * math.pi / 180;
    const p2 = _kaabaLat * math.pi / 180;
    final dl = (_kaabaLon - lon) * math.pi / 180;
    final y = math.sin(dl) * math.cos(p2);
    final x =
        math.cos(p1) * math.sin(p2) -
        math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }

  double get distanceToKaabaKm => distanceMeters(_kaabaLat, _kaabaLon) / 1000;

  double distanceMeters(double lat2, double lon2) {
    const r = 6371000.0;
    final p1 = lat * math.pi / 180;
    final p2 = lat2 * math.pi / 180;
    final dp = p2 - p1;
    final dl = (lon2 - lon) * math.pi / 180;
    final a =
        math.pow(math.sin(dp / 2), 2) +
        math.cos(p1) * math.cos(p2) * math.pow(math.sin(dl / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  PrayerPlace copyWith({String? city, String? country}) => PrayerPlace(
    lat: lat,
    lon: lon,
    city: city ?? this.city,
    country: country ?? this.country,
    timezone: timezone,
    isGps: isGps,
  );

  Map<String, dynamic> toJson() => {
    'lat': lat,
    'lon': lon,
    'city': city,
    'country': country,
    'tz': timezone,
    'gps': isGps,
  };

  factory PrayerPlace.fromJson(Map<String, dynamic> j) => PrayerPlace(
    lat: (j['lat'] as num).toDouble(),
    lon: (j['lon'] as num).toDouble(),
    city: j['city'] as String?,
    country: j['country'] as String?,
    timezone: j['tz'] as String?,
    isGps: j['gps'] as bool? ?? false,
  );
}
