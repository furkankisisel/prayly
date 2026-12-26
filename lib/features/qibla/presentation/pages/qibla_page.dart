import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/l10n_ext.dart';
import '../../../../shared/ui.dart';
import '../../../prayer_times/domain/entities/prayer_place.dart';
import '../../../prayer_times/presentation/controllers/prayer_times_controller.dart';
import '../../../today/place_sheet.dart';

/// Signed shortest turn from [heading] to [target], in (-180, 180].
double turnTo(double target, double heading) {
  final d = (target - heading) % 360;
  return d > 180 ? d - 360 : d;
}

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  static const _tolerance = 4.0;

  StreamSubscription<CompassEvent>? _sub;
  Timer? _noSensorTimer;
  double? _magnetic;
  double? _accuracy;
  bool _noSensor = false;
  bool _wasAligned = false;

  /// Unwrapped angle, so the dial never spins the long way round past north.
  double _dial = 0;

  PrayerPlace? _declinationFor;
  double _declination = 0;

  @override
  void initState() {
    super.initState();
    final mobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!mobile) {
      _noSensor = true;
      return;
    }
    _sub = FlutterCompass.events?.listen(_onCompass, onError: (_) {});
    _noSensorTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _magnetic == null) setState(() => _noSensor = true);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _noSensorTimer?.cancel();
    super.dispose();
  }

  /// A compass points at magnetic north; the qibla is measured from true
  /// north. In Turkey the difference is about six degrees.
  Future<void> _loadDeclination(PrayerPlace place) async {
    _declinationFor = place;
    try {
      final d = await const MethodChannel('geomagnetic').invokeMethod<double>(
        'declination',
        {'lat': place.lat, 'lon': place.lon},
      );
      if (mounted && d != null) setState(() => _declination = d);
    } catch (_) {
      // iOS already reports true heading; elsewhere stay on magnetic north.
    }
  }

  void _onCompass(CompassEvent e) {
    final h = e.heading;
    if (h == null || !mounted) return;
    final heading = (h + _declination) % 360;
    setState(() {
      _noSensor = false;
      _magnetic = h;
      _accuracy = e.accuracy;
      _dial += turnTo(-heading, _dial);
    });
    final qibla = context.read<PrayerTimesController>().place.qiblaBearing;
    final aligned = turnTo(qibla, heading).abs() <= _tolerance;
    if (aligned && !_wasAligned) HapticFeedback.heavyImpact();
    _wasAligned = aligned;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final times = context.watch<PrayerTimesController>();
    final place = times.place;
    if (_declinationFor != place) _loadDeclination(place);

    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final qibla = place.qiblaBearing;
    final heading = _magnetic == null ? null : (_magnetic! + _declination) % 360;
    final turn = heading == null ? null : turnTo(qibla, heading);
    final aligned = turn != null && turn.abs() <= _tolerance;
    final poor = (_accuracy ?? 0) < 0 || (_accuracy ?? 0) >= 45;
    final good = PrayerColors.of(context).congregation;

    final instruction = turn == null
        ? (_noSensor ? l10n.qiblaNoSensor(qibla.round()) : l10n.qiblaStarting)
        : aligned
        ? l10n.qiblaFacing
        : turn > 0
        ? l10n.qiblaRight(turn.abs().round())
        : l10n.qiblaLeft(turn.abs().round());

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.navigationQibla, style: text.headlineSmall),
                const SizedBox(height: 16),
                Semantics(
                  liveRegion: aligned,
                  child: Text(
                    instruction,
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(
                      color: aligned ? good : scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: SizedBox.square(
                    dimension: math.min(box.maxWidth - 48, 340),
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _DialPainter(
                          rotation: _magnetic == null
                              ? 0
                              : _dial * math.pi / 180,
                          qibla: qibla * math.pi / 180,
                          aligned: aligned,
                          ring: scheme.surfaceContainerLowest,
                          tick: scheme.onSurfaceVariant,
                          strong: scheme.onSurface,
                          needle: aligned ? good : scheme.secondary,
                          north: scheme.error,
                          labels: [
                            l10n.compassN,
                            l10n.compassE,
                            l10n.compassS,
                            l10n.compassW,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (heading != null && poor) ...[
                  Notice(
                    icon: Icons.all_inclusive,
                    text: l10n.qiblaCalibrate,
                    warm: true,
                  ),
                  const SizedBox(height: 12),
                ],
                AppCard(
                  onTap: () => showPlaceSheet(context),
                  child: Row(
                    children: [
                      const Icon(Icons.place_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              place.city ?? l10n.currentLocation,
                              style: text.titleMedium,
                            ),
                            Text(
                              l10n.qiblaFacts(
                                qibla.toStringAsFixed(0),
                                place.distanceToKaabaKm.round(),
                              ),
                              style: text.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  final double rotation;
  final double qibla;
  final bool aligned;
  final Color ring, tick, strong, needle, north;
  final List<String> labels;

  _DialPainter({
    required this.rotation,
    required this.qibla,
    required this.aligned,
    required this.ring,
    required this.tick,
    required this.strong,
    required this.needle,
    required this.north,
    required this.labels,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(c, r, Paint()..color = ring);

    // Fixed mark: where the top of the phone points.
    final mark = Paint()..color = aligned ? needle : strong;
    canvas.drawRect(Rect.fromCenter(center: Offset(r, 5), width: 8, height: 18), mark);

    canvas
      ..save()
      ..translate(r, r)
      ..rotate(rotation);

    final p = Paint()..isAntiAlias = true;
    for (var i = 0; i < 72; i++) {
      final major = i % 18 == 0, mid = i % 6 == 0;
      canvas.save();
      canvas.rotate(i * math.pi / 36);
      p.color = major ? strong : tick.withValues(alpha: mid ? .8 : .35);
      final h = major ? 16.0 : (mid ? 11.0 : 6.0);
      canvas.drawRect(Rect.fromLTWH(-1.5, -r + 18, 3, h), p);
      canvas.restore();
    }
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: AppTheme.figures(size: 20, color: i == 0 ? north : strong),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(math.sin(a) * (r - 54), -math.cos(a) * (r - 54));
      canvas.rotate(-rotation); // letters stay upright
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Qibla needle: a pixel-stepped minaret ending in the Kaaba.
    canvas.rotate(qibla);
    const u = 6.0;
    final tip = -r * .56;
    p
      ..color = needle
      ..isAntiAlias = false;
    canvas.drawRect(Rect.fromLTRB(-u / 2, tip, u / 2, r * .2), p);
    canvas.drawRect(Rect.fromLTRB(-u * 1.5, -r * .1, u * 1.5, r * .2), p);
    canvas.drawRect(Rect.fromLTRB(-u * 2.5, tip + u * 5, u * 2.5, tip + u * 6), p);
    canvas.translate(0, tip);
    final k = Rect.fromCenter(center: Offset.zero, width: 44, height: 44);
    canvas.drawRect(k.inflate(3), p);
    p.color = const Color(0xFF15171F);
    canvas.drawRect(k, p);
    p.color = AppColors.lamp;
    canvas.drawRect(Rect.fromLTWH(k.left, k.top + 10, k.width, 5), p);
    canvas.drawRect(Rect.fromLTWH(4, 4, 8, 18), p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.rotation != rotation ||
      o.qibla != qibla ||
      o.aligned != aligned ||
      o.ring != ring;
}
