import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/companion_models.dart';

class CompanionException implements Exception {
  /// Error code raised by the SQL functions, or `network` / `http_500`.
  final String code;
  const CompanionException(this.code);
  @override
  String toString() => 'CompanionException($code)';
}

/// Talks to the Supabase project described in `supabase/companion.sql`.
///
/// Tables are closed to clients; everything goes through the `companion_*`
/// functions, which enforce circle, distance, time window and blocks.
class CompanionApi {
  CompanionApi({
    http.Client? client,
    this.url = const String.fromEnvironment('SUPABASE_URL'),
    this.anonKey = const String.fromEnvironment('SUPABASE_ANON_KEY'),
  }) : _client = client ?? http.Client();

  static const _sessionKey = 'companion_session_v1';

  final http.Client _client;
  final String url;
  final String anonKey;

  bool get configured => url.isNotEmpty && anonKey.isNotEmpty;

  String? _token;
  DateTime _expires = DateTime(0);
  Future<String>? _signingIn;

  Future<String> _accessToken() {
    if (_token != null && DateTime.now().isBefore(_expires)) {
      return Future.value(_token);
    }
    return _signingIn ??= _signIn().whenComplete(() => _signingIn = null);
  }

  Future<String> _signIn() async {
    final prefs = await SharedPreferences.getInstance();
    final refresh = prefs.getString(_sessionKey);
    http.Response res;
    if (refresh == null) {
      res = await _post('/auth/v1/signup', const {});
    } else {
      res = await _post('/auth/v1/token?grant_type=refresh_token', {
        'refresh_token': refresh,
      });
      // Only a rejected token justifies abandoning the old identity.
      if (res.statusCode == 400 || res.statusCode == 401) {
        res = await _post('/auth/v1/signup', const {});
      }
    }
    if (res.statusCode >= 300) {
      throw CompanionException('http_${res.statusCode}');
    }
    final j = jsonDecode(res.body) as Map<String, dynamic>;
    _token = j['access_token'] as String;
    _expires = DateTime.now().add(
      Duration(seconds: (j['expires_in'] as int? ?? 3600) - 60),
    );
    await prefs.setString(_sessionKey, j['refresh_token'] as String);
    return _token!;
  }

  Future<http.Response> _post(String path, Object body, {String? token}) async {
    try {
      return await _client
          .post(
            Uri.parse('$url$path'),
            headers: {
              'apikey': anonKey,
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
    } catch (_) {
      throw const CompanionException('network');
    }
  }

  Future<dynamic> _rpc(String fn, Map<String, Object?> args) async {
    if (!configured) throw const CompanionException('not_configured');
    final res = await _post(
      '/rest/v1/rpc/$fn',
      args,
      token: await _accessToken(),
    );
    final text = utf8.decode(res.bodyBytes);
    if (res.statusCode >= 300) {
      String? code;
      try {
        code = (jsonDecode(text) as Map<String, dynamic>)['message'] as String?;
      } catch (_) {
        // Not a PostgREST error body.
      }
      throw CompanionException(code ?? 'http_${res.statusCode}');
    }
    return text.isEmpty ? null : jsonDecode(text);
  }

  Future<void> saveProfile(CompanionProfile p) => _rpc(
    'companion_save_profile',
    {'p_name': p.name, 'p_circle': p.circle.name},
  );

  Future<List<CompanionPlan>> nearby(double lat, double lon) async {
    final rows = await _rpc('companion_nearby', {
      // ~1 km precision: enough to search, useless to track someone.
      'p_lat': double.parse(lat.toStringAsFixed(2)),
      'p_lon': double.parse(lon.toStringAsFixed(2)),
    });
    return [
      for (final r in rows as List)
        CompanionPlan.fromJson(r as Map<String, dynamic>),
    ];
  }

  Future<void> create({
    required String mosqueName,
    required double lat,
    required double lon,
    required String prayer,
    required DateTime meetAt,
    required MeetSpot spot,
  }) => _rpc('companion_create', {
    'p_mosque_name': mosqueName,
    'p_lat': lat,
    'p_lon': lon,
    'p_prayer': prayer,
    'p_meet_at': meetAt.toUtc().toIso8601String(),
    'p_spot': spot.name,
  });

  Future<void> join(String plan) => _rpc('companion_join', {'p_plan': plan});

  /// Leaving your own plan cancels it for everyone.
  Future<void> leave(String plan) => _rpc('companion_leave', {'p_plan': plan});

  Future<void> signal(String plan, Signal s) =>
      _rpc('companion_signal', {'p_plan': plan, 'p_signal': s.name});

  Future<void> reportAndBlock(String user, String plan) =>
      _rpc('companion_report', {'p_user': user, 'p_plan': plan});

  /// Removes the profile, plans and memberships from the server. The anonymous
  /// session is kept so that a suspended account cannot simply start over.
  Future<void> deleteMe() => _rpc('companion_delete_me', const {});
}
