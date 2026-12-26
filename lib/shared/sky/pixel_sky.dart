import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_theme.dart';
import 'scene_colors.dart';
import 'sky_phase.dart';

/// Pixel-art scene behind the home and level screens.
///
/// The five lights (two windows, the door, two windows) are today's five
/// prayers. [stage] 0..7 decides how much of the mosque has been built.
class PixelSky extends StatelessWidget {
  final SkyPhase phase;
  final double celestial;
  final bool moon;
  final int stage;
  final List<bool> lit;

  /// Draws the next, not yet earned part as a faint outline.
  final bool ghostNext;

  /// Overrides the active theme's palette, for previews.
  final AppPalette? palette;
  final Widget? child;

  const PixelSky({
    super.key,
    required this.phase,
    required this.celestial,
    required this.moon,
    required this.stage,
    required this.lit,
    this.ghostNext = false,
    this.palette,
    this.child,
  });

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: PixelSkyPainter(
        phase: phase,
        colors: SceneColors.of(phase, palette ?? PaletteTheme.of(context)),
        // Quantised so the scene repaints only when a pixel actually moves.
        celestial: (celestial * 90).round() / 90,
        moon: moon,
        stage: stage,
        lit: lit,
        ghostNext: ghostNext,
      ),
      child: child,
    ),
  );
}

class PixelSkyPainter extends CustomPainter {
  static const _cols = 96;

  final SkyPhase phase;
  final SceneColors colors;
  final double celestial;
  final bool moon;
  final int stage;
  final List<bool> lit;
  final bool ghostNext;

  PixelSkyPainter({
    required this.phase,
    required this.colors,
    required this.celestial,
    required this.moon,
    required this.stage,
    required this.lit,
    required this.ghostNext,
  });

  late Canvas _c;
  late double _px;
  late int _rows;
  final _paint = Paint()..isAntiAlias = false;

  void _cell(num x, num y, num w, num h, Color color) {
    _paint.color = color;
    // Snapping both edges avoids hairline seams between neighbouring cells.
    final l = (x * _px).roundToDouble(), t = (y * _px).roundToDouble();
    final r = ((x + w) * _px).roundToDouble();
    final b = ((y + h) * _px).roundToDouble();
    _c.drawRect(Rect.fromLTRB(l, t, r, b), _paint);
  }

  static const _groundRows = 5;

  /// Like [_cell] but [up] is measured from the ground to the shape's base.
  void _up(num x, num up, num w, num h, Color color) =>
      _cell(x, _rows - _groundRows - up - h, w, h, color);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return; // first frame, before the window has a size
    _c = canvas;
    _px = size.width / _cols;
    _rows = (size.height / _px).ceil();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    _sky();
    if (phase.darkSky) _stars();
    _celestialBody();
    if (!phase.darkSky) _clouds();
    _hills();
    for (var part = 0; part <= stage; part++) {
      _part(part, 1);
    }
    if (ghostNext && stage < 7) _part(stage + 1, .28);
    _ground();
    _lights();
    canvas.restore();
  }

  Color _skyAt(double t) => t < .6
      ? Color.lerp(colors.sky[0], colors.sky[1], t / .6)!
      : Color.lerp(colors.sky[1], colors.sky[2], (t - .6) / .4)!;

  void _sky() {
    const bands = 13;
    final h = _rows / bands;
    for (var i = 0; i < bands; i++) {
      final y = (i * h).floor();
      final color = _skyAt(i / (bands - 1));
      _cell(0, y, _cols, h.ceil() + 1, color);
      if (i == 0) continue;
      // One dithered row softens each step the way 8-bit skies did.
      for (var x = i.isEven ? 0 : 2; x < _cols; x += 4) {
        _cell(x, y - 1, 2, 1, color);
      }
    }
  }

  void _stars() {
    final rnd = math.Random(11);
    final dim = phase == SkyPhase.night ? 1.0 : .55;
    for (var i = 0; i < 46; i++) {
      final x = rnd.nextInt(_cols),
          y = rnd.nextInt(math.max(1, (_rows * .62).floor()));
      final a = (.25 + rnd.nextDouble() * .6) * dim;
      _cell(x, y, 1, 1, AppColors.lamp.withValues(alpha: a));
      if (i % 12 == 0) {
        final soft = AppColors.lamp.withValues(alpha: a * .55);
        _cell(x - 1, y, 1, 1, soft);
        _cell(x + 1, y, 1, 1, soft);
        _cell(x, y - 1, 1, 1, soft);
        _cell(x, y + 1, 1, 1, soft);
      }
    }
  }

  void _disc(double cx, double cy, int r, Color color, {double biteDx = 0}) {
    for (var y = -r; y <= r; y++) {
      for (var x = -r; x <= r; x++) {
        if (x * x + y * y > r * r + r * .6) continue;
        if (biteDx != 0) {
          final dx = x - biteDx, dy = y + 1;
          if (dx * dx + dy * dy <= r * r) continue;
        }
        _cell(cx.round() + x, cy.round() + y, 1, 1, color);
      }
    }
  }

  void _celestialBody() {
    final x = 7 + celestial * (_cols - 14);
    final horizon = _rows - _groundRows - 8;
    final y = horizon - math.sin(math.pi * celestial) * _rows * .34;
    if (moon) {
      _disc(x, y, 5, AppColors.lamp, biteDx: 3);
    } else {
      _disc(x, y, 7, const Color(0x40FFF1C4));
      _disc(
        x,
        y,
        5,
        phase == SkyPhase.afternoon
            ? const Color(0xFFFFC85A)
            : const Color(0xFFFFE08A),
      );
    }
  }

  void _clouds() {
    const c = Color(0xB3FFFFFF);
    void cloud(num x, double y) {
      final r = (_rows * y).floor();
      _cell(x + 3, r, 7, 2, c);
      _cell(x, r + 2, 15, 2, c);
    }

    cloud(8, .5);
    cloud(72, .42);
    cloud(60, .62);
  }

  void _hills() {
    final far = Color.lerp(colors.shade, colors.sky[2], .55)!;
    for (var x = 0; x < _cols; x++) {
      final h =
          7 +
          3 * math.sin(x * .09 + 1) +
          2 * math.sin(x * .23) +
          (x % 5 == 0 ? 1 : 0);
      _up(x, 0, 1, h.floor(), far);
    }
  }

  void _dome(num cx, num base, int r, double a) {
    final light = colors.dome.withValues(alpha: a);
    final dark = Color.lerp(
      colors.dome,
      colors.shade,
      .45,
    )!.withValues(alpha: a);
    for (var y = 0; y < r; y++) {
      final half = math.sqrt(r * r - y * y).round();
      _up(cx - half, base + y, half, 1, light);
      _up(cx, base + y, half, 1, dark);
    }
  }

  void _finial(num x, num up, double a) {
    final c = (stage >= 7 || phase.darkSky ? AppColors.lamp : colors.shade)
        .withValues(alpha: a);
    _up(x, up, 1, 2, c);
    _up(x - 1, up + 2, 1, 2, c);
    _up(x, up + 3, 2, 1, c);
  }

  void _minaret(num x, int h, double a) {
    final wall = colors.wall.withValues(alpha: a);
    final shade = colors.shade.withValues(alpha: a);
    _up(x, 0, 2, h, wall);
    _up(x + 2, 0, 1, h, shade);
    _up(x - 1, h * .62, 5, 1.0, shade);
    _up(x - 1, h * .62 + 1, 5, 1.0, wall);
    final cone = colors.dome.withValues(alpha: a);
    _up(x, h, 3, 2, cone);
    _up(x + 1, h + 2, 1, 4, cone);
    _finial(x + 1, h + 6, a);
  }

  void _block(num x, num w, num h, double a) {
    _up(x, 0, w, h, colors.wall.withValues(alpha: a));
    _up(x + w * .6, 0, w * .4, h, colors.shade.withValues(alpha: a));
    _up(x - 1, h, w + 2, 1, colors.shade.withValues(alpha: a));
  }

  void _cypress(num x, int h, double a) {
    final leaf = Color.lerp(
      const Color(0xFF2E6A4B),
      colors.shade,
      phase.darkSky ? .75 : .15,
    )!.withValues(alpha: a);
    _up(x, 1, 3, h, leaf);
    _up(x - 1, 2, 5, h * .55, leaf);
    _up(x + 1, h + 1, 1, 2, leaf);
  }

  void _part(int part, double a) {
    switch (part) {
      case 0: // a small prayer room
        _block(35, 26, 12, a);
        if (stage < 1) {
          _dome(48, 13, 6, a);
          _finial(48, 19, a);
        }
      case 1: // the main dome on its drum
        _up(38, 13, 20, 3, colors.wall.withValues(alpha: a));
        _up(50, 13, 8, 3, colors.shade.withValues(alpha: a));
        _dome(48, 16, 10, a);
        _finial(48, 26, a);
      case 2:
        _minaret(23, 34, a);
      case 3:
        _minaret(70, 34, a);
      case 4: // side wings with half domes
        _block(28, 7, 9, a);
        _block(61, 7, 9, a);
        _dome(31.5, 10, 4, a);
        _dome(64.5, 10, 4, a);
      case 5: // the garden
        _cypress(9, 13, a);
        _cypress(15, 9, a);
        _cypress(79, 10, a);
        _cypress(85, 14, a);
      case 6: // mahya: lights strung between the minarets
        for (var i = 0; i <= 14; i++) {
          final t = i / 14;
          final sag = math.sin(math.pi * t) * 4;
          _up(
            (26 + t * 44).round(),
            (35 - sag).round(),
            1,
            1,
            AppColors.lamp.withValues(alpha: a),
          );
        }
      case 7: // two more minarets
        _minaret(4, 25, a);
        _minaret(90, 25, a);
    }
  }

  void _ground() {
    _cell(0, _rows - _groundRows, _cols, _groundRows + 1, colors.shade);
    _cell(0, _rows - _groundRows, _cols, 1, colors.wall);
  }

  void _lights() {
    final off = phase.darkSky
        ? Color.lerp(colors.shade, Colors.black, .35)!
        : Color.lerp(colors.shade, const Color(0xFF3C4A66), .7)!;
    const xs = [37, 41, 46, 53, 57];
    for (var i = 0; i < 5; i++) {
      final on = i < lit.length && lit[i];
      final door = i == 2;
      final x = xs[i], w = door ? 4 : 2, h = door ? 7 : 4, up = door ? 0 : 4;
      if (on) {
        final glow = AppColors.lamp.withValues(
          alpha: phase.darkSky ? .22 : .35,
        );
        _up(x - 1, up, w + 2, h + 1, glow);
      }
      final color = on
          ? (phase.darkSky ? AppColors.lamp : const Color(0xFFFFC44D))
          : off;
      _up(x, up, w, h, color);
      if (door) {
        _up(x + 1, h, 2, 1, color);
      } else {
        _up(x, up + h, w, 1, color.withValues(alpha: .6));
      }
    }
  }

  @override
  bool shouldRepaint(PixelSkyPainter old) =>
      old.phase != phase ||
      old.colors != colors ||
      old.celestial != celestial ||
      old.moon != moon ||
      old.stage != stage ||
      old.ghostNext != ghostNext ||
      old.lit.join() != lit.join();
}
