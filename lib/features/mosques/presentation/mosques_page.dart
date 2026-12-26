import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../shared/l10n_ext.dart';
import '../../../shared/ui.dart';
import '../../companion/presentation/companion_section.dart';
import '../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../prayer_tracker/presentation/widgets/mosque_picker.dart';
import '../domain/mosque.dart';
import 'mosque_sheet.dart';
import 'mosques_controller.dart';

class MosquesPage extends StatefulWidget {
  const MosquesPage({super.key});

  @override
  State<MosquesPage> createState() => _MosquesPageState();
}

class _MosquesPageState extends State<MosquesPage> {
  final _map = MapController();
  bool _all = false;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final times = context.watch<PrayerTimesController>();
    final controller = context.watch<MosquesController>();
    final place = times.place;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.ensure(place);
    });

    final mosques = controller.mosques;
    final shown = _all ? mosques : mosques.take(6).toList();

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () async {
          if (place.isGps) await times.useDeviceLocation(silent: true);
          await controller.ensure(times.place, force: true);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(l10n.nearbyMosques, style: text.headlineSmall),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 250,
                child: _Map(
                  // A new place means a new camera position.
                  key: ValueKey('${place.lat},${place.lon}'),
                  controller: _map,
                  center: LatLng(place.lat, place.lon),
                  mosques: mosques,
                  onTap: (m) => showMosqueSheet(context, m),
                ),
              ),
            ),
            if (!place.isGps) ...[
              const SizedBox(height: 12),
              Notice(
                icon: Icons.near_me_outlined,
                text: l10n.mosquesCityCenter(
                  place.city ?? l10n.currentLocation,
                ),
                actionLabel: l10n.useMyLocation,
                onAction: () => times.useDeviceLocation(),
              ),
            ],
            const SizedBox(height: 12),
            if (controller.loading && mosques.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (mosques.isEmpty)
              Notice(
                icon: controller.failed ? Icons.cloud_off : Icons.search_off,
                text: controller.failed
                    ? l10n.mosquesFailed
                    : l10n.mosquesEmpty,
                actionLabel: l10n.retry,
                onAction: () => controller.ensure(place, force: true),
              )
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (i, m) in shown.indexed) ...[
                      if (i > 0) const Divider(),
                      _MosqueRow(mosque: m, times: times),
                    ],
                    if (mosques.length > shown.length) ...[
                      const Divider(),
                      TextButton(
                        onPressed: () => setState(() => _all = true),
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          foregroundColor: scheme.primary,
                        ),
                        child: Text(l10n.showAll(mosques.length)),
                      ),
                    ],
                  ],
                ),
              ),
            const CompanionSection(),
          ],
        ),
      ),
    );
  }
}

/// What "be there for the next prayer" looks like from here.
String reachText(BuildContext context, Mosque m, PrayerTimesController times) {
  final l10n = context.l10n;
  final next = times.nextFard;
  final name = localizedPrayer(l10n, next.name);
  final r = reachFor(m.walkMinutes, next.time.difference(DateTime.now()));
  return switch (r.reach) {
    Reach.comfortable when r.minutes > 90 => l10n.reachWalk(m.walkMinutes),
    Reach.comfortable => l10n.reachLeaveIn(r.minutes, name),
    Reach.leaveSoon => l10n.reachLeaveIn(r.minutes, name),
    Reach.leaveNow => l10n.reachNow(name),
    Reach.late => l10n.reachLate(name, r.minutes),
  };
}

class _MosqueRow extends StatelessWidget {
  final Mosque mosque;
  final PrayerTimesController times;
  const _MosqueRow({required this.mosque, required this.times});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => showMosqueSheet(context, mosque),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mosque.name ?? l10n.unnamedMosque,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    reachText(context, mosque, times),
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(formatDistance(mosque.distance), style: text.labelLarge),
            IconButton(
              tooltip: l10n.directions,
              icon: const Icon(Icons.directions_walk),
              onPressed: () => openExternal(context, mosque.directions),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> openExternal(BuildContext context, Uri uri) async {
  final failed = context.l10n.cantOpenMaps;
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Reported below.
  }
  if (!ok && context.mounted) showMessage(context, failed);
}

class _Map extends StatelessWidget {
  final MapController controller;
  final LatLng center;
  final List<Mosque> mosques;
  final ValueChanged<Mosque> onTap;
  const _Map({
    super.key,
    required this.controller,
    required this.center,
    required this.mosques,
    required this.onTap,
  });

  // Inverts the daylight map and turns the hue back, so water stays blue.
  static const _dark = ColorFilter.matrix([
    -.21, -.64, -.07, 0, 235, //
    -.21, -.64, -.07, 0, 240, //
    -.20, -.60, -.02, 0, 252, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14.6,
        minZoom: 5,
        maxZoom: 18,
        backgroundColor: scheme.surfaceContainerHigh,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.koralabs.prayly',
          tileBuilder: dark
              ? (_, tile, _) => ColorFiltered(colorFilter: _dark, child: tile)
              : null,
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: center,
              width: 22,
              height: 22,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF2F6FB5),
                  border: Border.all(color: Colors.white, width: 3),
                ),
              ),
            ),
            // Farthest first, so the nearest ends up on top.
            for (final m in mosques.reversed)
              Marker(
                point: LatLng(m.lat, m.lon),
                width: 44,
                height: 44,
                child: Semantics(
                  button: true,
                  label: m.name ?? context.l10n.unnamedMosque,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(m),
                    child: Center(
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: scheme.secondary,
                          border: Border.all(
                            color: scheme.surfaceContainerLowest,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.mosque,
                          size: 18,
                          color: scheme.onSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: ColoredBox(
            color: scheme.surface.withValues(alpha: .8),
            child: InkWell(
              onTap: () => launchUrl(
                Uri.parse('https://www.openstreetmap.org/copyright'),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  '© OpenStreetMap',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
