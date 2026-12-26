import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Prayer log and settings as one JSON file that the user keeps.
abstract final class Backup {
  static const _channel = MethodChannel('backup');

  /// The sign-in of "go together" is a secret and belongs to one install; the
  /// photo is a file path and the rest can be fetched or worked out again.
  static bool _skipped(String key) =>
      key.startsWith('companion_') ||
      key.startsWith('widget_') ||
      key.startsWith('mosques_cache') ||
      key == 'profile_image';

  static String encode(SharedPreferences prefs) => jsonEncode({
    'app': 'prayly',
    'version': 1,
    'data': {
      for (final k in prefs.getKeys())
        if (!_skipped(k))
          k: switch (prefs.get(k)) {
            // JSON would turn 41.0 into a whole number on the way back.
            final double v => {'double': v},
            final v => v,
          },
    },
  });

  /// Returns false, changing nothing, if [text] is not a Prayly backup.
  static Future<bool> restore(SharedPreferences prefs, String text) async {
    final Map<String, dynamic> data;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (j['app'] != 'prayly' || j['version'] != 1) return false;
      data = j['data'] as Map<String, dynamic>;
    } catch (_) {
      return false;
    }
    for (final MapEntry(:key, :value) in data.entries) {
      if (_skipped(key)) continue;
      switch (value) {
        case final bool v:
          await prefs.setBool(key, v);
        case final int v:
          await prefs.setInt(key, v);
        case final String v:
          await prefs.setString(key, v);
        case {'double': final num v}:
          await prefs.setDouble(key, v.toDouble());
        case final List<dynamic> v:
          await prefs.setStringList(key, v.whereType<String>().toList());
      }
    }
    return true;
  }

  /// Asks where to save. False if the user backed out.
  static Future<bool> save() async {
    final prefs = await SharedPreferences.getInstance();
    final day = DateTime.now().toIso8601String().substring(0, 10);
    return await _channel.invokeMethod<bool>('save', {
          'name': 'prayly-$day.json',
          'text': encode(prefs),
        }) ??
        false;
  }

  /// Null if the user backed out.
  static Future<String?> pick() => _channel.invokeMethod<String>('open');

  /// Everything is read once at start, so a restored backup needs a new start.
  static Future<void> restartApp() => _channel.invokeMethod<void>('restart');
}
