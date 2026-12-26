import 'package:flutter/foundation.dart';

import '../../prayer_times/domain/entities/prayer_place.dart';
import '../data/mosque_service.dart';
import '../domain/mosque.dart';

class MosquesController extends ChangeNotifier {
  MosquesController({MosqueService? service})
    : _service = service ?? MosqueService();
  final MosqueService _service;

  List<Mosque> mosques = const [];
  bool loading = false;
  bool failed = false;
  PrayerPlace? _loadedFor;

  /// Loads once per place. After a failure only [force] (the retry button or
  /// pull-to-refresh) tries again; the page calls this on every rebuild.
  Future<void> ensure(PrayerPlace place, {bool force = false}) async {
    final near =
        _loadedFor != null &&
        _loadedFor!.distanceMeters(place.lat, place.lon) < 150;
    if (!force && near) return;
    _loadedFor = place;
    loading = true;
    failed = false;
    notifyListeners();
    final cached = await _service.cached(place);
    if (_loadedFor != place) return;
    if (cached != null) {
      mosques = cached;
      notifyListeners();
    } else {
      mosques = const [];
    }
    try {
      final fresh = await _service.nearby(place);
      if (_loadedFor != place) return; // the user moved on meanwhile
      mosques = fresh;
    } catch (e) {
      debugPrint('Mosque search failed: $e');
      if (_loadedFor != place) return;
      failed = true;
    }
    loading = false;
    notifyListeners();
  }
}
