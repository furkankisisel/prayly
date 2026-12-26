import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../prayer_times/domain/entities/prayer_place.dart';
import '../domain/mosque.dart';

/// Finds mosques in OpenStreetMap data.
///
/// Photon is fast but carries no religion tag, so its hits are filtered by
/// name. Overpass knows the religion but its public servers are often busy, so
/// it is only the fallback.
class MosqueService {
  MosqueService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _cacheKey = 'mosques_cache_v2';
  static const _radiiKm = [2.5, 8, 25];
  static const _enough = 4;
  static const _headers = {'User-Agent': 'Prayly/1.0 (prayer times app)'};

  /// Widens the search until there are a few results to choose from.
  Future<List<Mosque>> nearby(PrayerPlace place) async {
    var found = <Mosque>[];
    Object? photonError;
    try {
      for (final km in _radiiKm) {
        found = parsePhoton(await _photon(place, km), place);
        if (found.length >= _enough) break;
      }
    } catch (e) {
      photonError = e;
    }
    if (found.length < _enough) {
      try {
        final more = parseOverpass(await _overpass(place), place);
        if (more.length > found.length) found = more;
      } catch (_) {
        if (found.isEmpty && photonError != null) throw photonError;
      }
    }
    if (found.isNotEmpty) await _save(place, found);
    return found;
  }

  // Three decimals (~100 m) are plenty and avoid sending an exact position.
  static String _round(double v) => v.toStringAsFixed(3);

  Future<String> _photon(PrayerPlace place, num km) async {
    final res = await _client
        .get(
          Uri.https('photon.komoot.io', '/reverse', {
            'lat': _round(place.lat),
            'lon': _round(place.lon),
            'radius': '$km',
            'limit': '50',
            'osm_tag': 'amenity:place_of_worship',
          }),
          headers: _headers,
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw http.ClientException('HTTP ${res.statusCode}');
    }
    return utf8.decode(res.bodyBytes);
  }

  Future<String> _overpass(PrayerPlace place) async {
    final q =
        '[out:json][timeout:15];'
        'nwr["amenity"="place_of_worship"]["religion"="muslim"]'
        '(around:15000,${_round(place.lat)},${_round(place.lon)});'
        'out center tags 80;';
    final res = await _client
        .post(
          Uri.https('overpass-api.de', '/api/interpreter'),
          headers: _headers,
          body: {'data': q},
        )
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw http.ClientException('HTTP ${res.statusCode}');
    }
    return utf8.decode(res.bodyBytes);
  }

  static final _mosqueWord = RegExp(
    r'cami|câmi|mescid|mescit|masjid|masjed|mosque|mosqu[ée]e|moschee|'
    r'mezquita|moschea|islam|müslüman|muslim|مسجد|جامع|清真寺',
    caseSensitive: false,
  );
  static final _otherFaith = RegExp(
    r'kilise|church|kirche|[ée]glise|iglesia|chapel|kapelle|chapelle|şapel|'
    r'katedral|cathedral|synagog|sinagog|havra|temple|tapına|cemevi|manast|'
    r'ayazma|patrik|aya |saint|sankt|st\. ',
    caseSensitive: false,
  );

  static bool _isMosque(String name, String? country) {
    if (_mosqueWord.hasMatch(name) || name == 'Ayasofya') return true;
    // In Turkey many mosques are mapped by bare name ("Hacı Bayram Veli").
    return country == 'TR' && !_otherFaith.hasMatch(name);
  }

  static List<Mosque> parsePhoton(String body, PrayerPlace place) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final hits = <Mosque>[];
    for (final f in (json['features'] as List? ?? const [])) {
      final p = f['properties'] as Map<String, dynamic>;
      final name = p['name'] as String?;
      if (name == null || !_isMosque(name, p['countrycode'] as String?)) {
        continue;
      }
      final c = f['geometry']['coordinates'] as List;
      final lat = (c[1] as num).toDouble(), lon = (c[0] as num).toDouble();
      hits.add(
        Mosque(
          id: '${p['osm_type']}${p['osm_id']}',
          name: name,
          area: (p['street'] ?? p['district'] ?? p['city']) as String?,
          lat: lat,
          lon: lon,
          distance: place.distanceMeters(lat, lon),
        ),
      );
    }
    return _tidy(hits);
  }

  static List<Mosque> parseOverpass(String body, PrayerPlace place) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final hits = <Mosque>[];
    for (final e in (json['elements'] as List? ?? const [])) {
      final pos = (e['center'] ?? e) as Map<String, dynamic>;
      final lat = (pos['lat'] as num?)?.toDouble();
      final lon = (pos['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) continue;
      final tags = (e['tags'] as Map<String, dynamic>?) ?? const {};
      hits.add(
        Mosque(
          id: '${(e['type'] as String)[0].toUpperCase()}${e['id']}',
          name: tags['name'] as String?,
          area: tags['addr:street'] as String?,
          lat: lat,
          lon: lon,
          distance: place.distanceMeters(lat, lon),
        ),
      );
    }
    return _tidy(hits);
  }

  /// Nearest first, with a mosque mapped twice (building and point) merged.
  static List<Mosque> _tidy(List<Mosque> hits) {
    // Named entries first, so that a nameless twin is the one dropped.
    hits.sort((a, b) {
      final named = (a.name == null ? 1 : 0) - (b.name == null ? 1 : 0);
      return named != 0 ? named : a.distance.compareTo(b.distance);
    });
    final out = <Mosque>[];
    for (final m in hits) {
      final twin = out.any(
        (o) =>
            (m.name == null || o.name == m.name) &&
            PrayerPlace(lat: m.lat, lon: m.lon).distanceMeters(o.lat, o.lon) <
                60,
      );
      if (!twin) out.add(m);
    }
    return out..sort((a, b) => a.distance.compareTo(b.distance));
  }

  Future<void> _save(PrayerPlace place, List<Mosque> found) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey,
      jsonEncode({
        'lat': place.lat,
        'lon': place.lon,
        'items': [for (final m in found) m.toJson()],
      }),
    );
  }

  /// Last result, if it was fetched within walking range of [place].
  Future<List<Mosque>?> cached(PrayerPlace place) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final from = PrayerPlace(
        lat: (j['lat'] as num).toDouble(),
        lon: (j['lon'] as num).toDouble(),
      );
      if (from.distanceMeters(place.lat, place.lon) > 1500) return null;
      return [
        for (final m in j['items'] as List)
          Mosque.fromJson(m as Map<String, dynamic>, place),
      ]..sort((a, b) => a.distance.compareTo(b.distance));
    } catch (_) {
      return null;
    }
  }
}
