import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mosques/domain/mosque.dart';
import '../../prayer_times/domain/entities/prayer_place.dart';
import '../data/companion_api.dart';
import '../domain/companion_models.dart';

class CompanionController extends ChangeNotifier {
  CompanionController({CompanionApi? api}) : api = api ?? CompanionApi();

  static const _nameKey = 'companion_name_v1';
  static const _circleKey = 'companion_circle_v1';

  final CompanionApi api;
  CompanionProfile? profile;
  List<CompanionPlan> plans = const [];
  bool loading = false;
  String? error;

  bool get configured => api.configured;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_nameKey);
    final circle = Circle.values.asNameMap()[prefs.getString(_circleKey)];
    if (name != null && circle != null) {
      profile = CompanionProfile(name: name, circle: circle);
      notifyListeners();
    }
  }

  Future<void> saveProfile(CompanionProfile p) async {
    await api.saveProfile(p);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, p.name);
    await prefs.setString(_circleKey, p.circle.name);
    profile = p;
    notifyListeners();
  }

  Future<void> refresh(PrayerPlace place) async {
    if (!configured || profile == null || loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      plans = await api.nearby(place.lat, place.lon);
    } on CompanionException catch (e) {
      error = e.code;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> create(
    PrayerPlace place, {
    required Mosque mosque,
    required String mosqueName,
    required String prayer,
    required DateTime meetAt,
    required MeetSpot spot,
  }) => _act(
    place,
    () => api.create(
      mosqueName: mosqueName,
      lat: mosque.lat,
      lon: mosque.lon,
      prayer: prayer,
      meetAt: meetAt,
      spot: spot,
    ),
  );

  Future<void> joinPlan(PrayerPlace place, CompanionPlan p) =>
      _act(place, () => api.join(p.id));
  Future<void> leavePlan(PrayerPlace place, CompanionPlan p) =>
      _act(place, () => api.leave(p.id));
  Future<void> send(PrayerPlace place, CompanionPlan p, Signal s) =>
      _act(place, () => api.signal(p.id, s));
  Future<void> report(PrayerPlace place, CompanionPlan p, String user) =>
      _act(place, () => api.reportAndBlock(user, p.id));

  Future<void> _act(PrayerPlace place, Future<void> Function() f) async {
    await f();
    await refresh(place);
  }

  Future<void> deleteAccount() async {
    await api.deleteMe();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nameKey);
    await prefs.remove(_circleKey);
    profile = null;
    plans = const [];
    notifyListeners();
  }
}
