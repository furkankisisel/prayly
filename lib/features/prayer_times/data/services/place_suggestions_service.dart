import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../domain/entities/prayer_place.dart';

/// Worldwide city search backed by the keyless Open-Meteo geocoding API.
class PlaceSuggestionsService {
  PlaceSuggestionsService({http.Client? client})
    : _client = client ?? http.Client();
  static final instance = PlaceSuggestionsService();

  final http.Client _client;
  final Map<String, List<PrayerPlace>> _cache = {};

  /// Returns matches, most relevant first. Throws when offline so the caller
  /// can tell "no match" apart from "no connection".
  Future<List<PrayerPlace>> fetch(
    String query, {
    String language = 'tr',
  }) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final key = '$language|${q.toLowerCase()}';
    final hit = _cache[key];
    if (hit != null) return hit;

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': q,
      'count': '40',
      'language': language,
      'format': 'json',
    });
    final resp = await _client.get(uri).timeout(const Duration(seconds: 8));
    if (resp.statusCode != 200) {
      throw http.ClientException('HTTP ${resp.statusCode}', uri);
    }
    final json =
        jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
    final results = [
      for (final r in (json['results'] as List? ?? const []))
        (score: _score(r as Map<String, dynamic>, q, language), r: r),
    ]..sort((a, b) => b.score.compareTo(a.score));
    final places = <PrayerPlace>[
      for (final (score: _, :r) in results.take(10))
        if (r['name'] != null && r['latitude'] != null)
          PrayerPlace(
            lat: (r['latitude'] as num).toDouble(),
            lon: (r['longitude'] as num).toDouble(),
            city: r['name'] as String,
            country: [
              if (r['admin2'] != null &&
                  r['admin2'] != r['name'] &&
                  r['admin2'] != r['admin1'])
                r['admin2'],
              if (r['admin1'] != null && r['admin1'] != r['name']) r['admin1'],
              if (r['country'] != null) r['country'],
            ].join(', '),
            timezone: r['timezone'] as String?,
          ),
    ];
    return _cache[key] = places;
  }

  /// The API ranks by spelling alone, which puts hamlets above cities. Bigger
  /// places, district centres and (in Turkish) places in Türkiye go first.
  static double _score(Map<String, dynamic> r, String q, String language) {
    final population = (r['population'] as num? ?? 0).toDouble();
    final name = _fold(r['name'] as String? ?? ''), query = _fold(q);
    final district = _fold('${r['admin2'] ?? ''}').replaceAll(' ilcesi', '');
    return math.log(population + 1) / math.ln10 +
        (name == query ? 3 : 0) +
        (name.startsWith(query) ? 5 : 0) +
        (name == district ? 4 : 0) +
        (language == 'tr' && r['country_code'] == 'TR' ? 4 : 0);
  }

  static String _fold(String s) {
    const from = 'çğıİöşüâîû', to = 'cgiiosuaiu';
    var out = s.replaceAll('İ', 'i').toLowerCase();
    for (var i = 0; i < from.length; i++) {
      out = out.replaceAll(from[i], to[i]);
    }
    return out;
  }
}
