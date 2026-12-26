import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Name, photo and "has seen onboarding". Never leaves the device.
class ProfileController extends ChangeNotifier {
  static const _nameKey = 'profile_name';
  static const _imageKey = 'profile_image';
  static const _doneKey = 'onboarding_name_chosen_v1';

  String? name;
  String? imagePath;
  bool onboarded = false;

  static Future<ProfileController> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_nameKey)?.trim();
    return ProfileController()
      ..name = (raw == null || raw.isEmpty) ? null : raw
      ..imagePath = prefs.getString(_imageKey)
      ..onboarded = prefs.getBool(_doneKey) ?? false;
  }

  Future<void> setName(String value) async {
    final v = value.trim();
    name = v.isEmpty ? null : v;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, v);
  }

  Future<void> setImage(String? path) async {
    imagePath = path;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (path == null) {
      await prefs.remove(_imageKey);
    } else {
      await prefs.setString(_imageKey, path);
    }
  }

  Future<void> finishOnboarding() async {
    onboarded = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_doneKey, true);
  }
}
