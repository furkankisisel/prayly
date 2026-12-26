import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../shared/l10n_ext.dart';
import '../../../../shared/ui.dart';
import '../../../mosques/presentation/mosques_controller.dart';
import '../../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../data/prayer_tracker_storage.dart';
import '../controllers/tracker_controller.dart';

/// Pick a visited mosque, a nearby one from the map, or type a name.
Future<PrayerLocation?> showMosquePicker(BuildContext context) =>
    showModalBottomSheet<PrayerLocation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          const FractionallySizedBox(heightFactor: .85, child: _MosquePicker()),
    );

String formatDistance(double metres) => metres < 1000
    ? '${(metres / 10).round() * 10} m'
    : '${(metres / 1000).toStringAsFixed(1)} km';

class _MosquePicker extends StatefulWidget {
  const _MosquePicker();

  @override
  State<_MosquePicker> createState() => _MosquePickerState();
}

class _MosquePickerState extends State<_MosquePicker> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    final place = context.read<PrayerTimesController>().place;
    final mosques = context.read<MosquesController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => mosques.ensure(place));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nearby = context.watch<MosquesController>();
    final visited = context.watch<TrackerController>().mosques;
    final q = _query.trim().toLowerCase();
    bool hit(String? name) => (name ?? '').toLowerCase().contains(q);

    void pick(PrayerLocation l) => Navigator.of(context).pop(l);

    final visitedHits = visited.reversed.where((m) => hit(m.name)).toList();
    final visitedIds = visited.map((m) => m.uniqueId).toSet();
    final nearHits = [
      for (final m in nearby.mosques)
        if (hit(m.name) &&
            !visitedIds.contains(m.toLocation(l10n.unnamedMosque).uniqueId))
          m,
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      children: [
        TextField(
          onChanged: (v) => setState(() => _query = v),
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.mosqueSearchOrName,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        if (_query.trim().length > 1)
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.useMosqueName(_query.trim())),
            onTap: () => pick(
              PrayerLocation(
                name: _query.trim(),
                firstVisited: DateTime.now(),
              ),
            ),
          ),
        if (visitedHits.isNotEmpty) ...[
          SectionTitle(l10n.visitedMosques),
          for (final m in visitedHits)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(m.name),
              onTap: () => pick(m),
            ),
        ],
        SectionTitle(l10n.nearbyMosques),
        if (nearby.loading && nearby.mosques.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (nearby.mosques.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(nearby.failed ? l10n.mosquesFailed : l10n.mosquesEmpty),
          ),
        for (final m in nearHits)
          ListTile(
            leading: const Icon(Icons.mosque_outlined),
            title: Text(m.name ?? l10n.unnamedMosque),
            subtitle: m.area == null ? null : Text(m.area!),
            trailing: Text(formatDistance(m.distance)),
            onTap: () => pick(m.toLocation(l10n.unnamedMosque)),
          ),
      ],
    );
  }
}
