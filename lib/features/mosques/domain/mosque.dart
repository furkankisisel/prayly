import 'dart:math' as math;

import '../../prayer_times/domain/entities/prayer_place.dart';
import '../../prayer_tracker/data/prayer_tracker_storage.dart';

class Mosque {
  final String id;

  /// Null when OpenStreetMap has no name for it.
  final String? name;
  final double lat;
  final double lon;
  final double distance; // metres, straight line

  /// Street or neighbourhood, to tell apart the many "Merkez Camii".
  final String? area;

  const Mosque({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    required this.distance,
    this.area,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'area': area,
    'lat': lat,
    'lon': lon,
  };

  factory Mosque.fromJson(Map<String, dynamic> j, PrayerPlace from) {
    final lat = (j['lat'] as num).toDouble(), lon = (j['lon'] as num).toDouble();
    return Mosque(
      id: j['id'] as String,
      name: j['name'] as String?,
      area: j['area'] as String?,
      lat: lat,
      lon: lon,
      distance: from.distanceMeters(lat, lon),
    );
  }

  /// Streets are rarely straight: 1.3 is the usual city detour factor, at a
  /// relaxed 75 m per minute.
  int get walkMinutes => math.max(1, (distance * 1.3 / 75).ceil());

  PrayerLocation toLocation(String fallbackName) => PrayerLocation(
    name: name ?? fallbackName,
    firstVisited: DateTime.now(),
    lat: lat,
    lon: lon,
  );

  Uri get directions => Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '$lat,$lon',
    'travelmode': 'walking',
  });

  Uri get mapLink => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$lat,$lon',
  });
}

enum Reach { comfortable, leaveSoon, leaveNow, late }

/// Can someone walking now be there when the prayer starts?
({Reach reach, int minutes}) reachFor(int walkMinutes, Duration untilPrayer) {
  final spare = untilPrayer.inMinutes - walkMinutes;
  if (spare > 15) return (reach: Reach.comfortable, minutes: spare);
  if (spare > 3) return (reach: Reach.leaveSoon, minutes: spare);
  if (spare >= 0) return (reach: Reach.leaveNow, minutes: spare);
  return (reach: Reach.late, minutes: -spare);
}
