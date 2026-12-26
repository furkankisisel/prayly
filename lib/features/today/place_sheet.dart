import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/l10n_ext.dart';
import '../prayer_times/data/services/place_suggestions_service.dart';
import '../prayer_times/domain/entities/prayer_place.dart';
import '../prayer_times/presentation/controllers/prayer_times_controller.dart';

Future<void> showPlaceSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const FractionallySizedBox(
    heightFactor: .85,
    child: PlacePicker(),
  ),
);

/// "Use my location" plus worldwide city search. Closes itself on success when
/// shown as a sheet; onboarding passes [onDone] instead.
class PlacePicker extends StatefulWidget {
  final VoidCallback? onDone;
  const PlacePicker({super.key, this.onDone});

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  Timer? _debounce;
  String _query = '';
  List<PrayerPlace>? _hits;
  bool _offline = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String q) {
    _query = q.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    final q = _query;
    if (q.length < 2) {
      setState(() => _hits = null);
      return;
    }
    List<PrayerPlace> hits = const [];
    var offline = false;
    try {
      hits = await PlaceSuggestionsService.instance.fetch(
        q,
        language: context.l10n.localeName,
      );
    } catch (_) {
      offline = true;
    }
    if (!mounted || q != _query) return;
    setState(() {
      _hits = hits;
      _offline = offline;
    });
  }

  void _finish() {
    if (!mounted) return;
    widget.onDone != null ? widget.onDone!() : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final times = context.watch<PrayerTimesController>();
    final scheme = Theme.of(context).colorScheme;
    final hits = _hits;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        FilledButton.icon(
          onPressed: times.locating
              ? null
              : () async {
                  if (await times.useDeviceLocation()) _finish();
                },
          icon: const Icon(Icons.near_me_outlined),
          label: Text(times.locating ? l10n.locating : l10n.useMyLocation),
        ),
        if (times.locationProblem != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              l10n.locationFailed,
              style: TextStyle(color: scheme.error),
            ),
          ),
        const SizedBox(height: 16),
        TextField(
          // Keeps its text when the error line above appears or disappears.
          key: const ValueKey('search'),
          onChanged: _onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            labelText: l10n.searchCity,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        if (_offline)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.searchOffline),
          )
        else if (hits != null && hits.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l10n.prayerTimesNoResults),
          )
        else
          for (final p in hits ?? const <PrayerPlace>[])
            ListTile(
              title: Text(p.city!),
              subtitle: Text(p.country ?? ''),
              onTap: () async {
                await times.selectPlace(p);
                _finish();
              },
            ),
      ],
    );
  }
}
