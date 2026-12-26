import 'package:flutter/material.dart';

/// Digits drawn on a 6x9 pixel grid, matching the sky scene.
///
/// The pixel typeface draws "5" almost like "S", which is not acceptable for
/// times. Every digit here has the same width, so a countdown never jumps.
class PixelNumber extends StatelessWidget {
  /// Digits and colons only.
  final String value;

  /// Size of one pixel; the number is nine of them high.
  final double unit;
  final Color? color;
  const PixelNumber(this.value, {super.key, this.unit = 5, this.color});

  static const _glyphs = {
    '0': [30, 51, 51, 51, 51, 51, 51, 51, 30],
    '1': [12, 28, 12, 12, 12, 12, 12, 12, 30],
    '2': [30, 51, 3, 3, 14, 28, 48, 48, 63],
    '3': [30, 51, 3, 3, 14, 3, 3, 51, 30],
    '4': [6, 14, 30, 54, 54, 63, 6, 6, 6],
    '5': [63, 48, 48, 62, 3, 3, 3, 51, 30],
    '6': [30, 51, 48, 62, 51, 51, 51, 51, 30],
    '7': [63, 3, 3, 6, 6, 12, 12, 12, 12],
    '8': [30, 51, 51, 30, 51, 51, 51, 51, 30],
    '9': [30, 51, 51, 51, 31, 3, 3, 51, 30],
    ':': [0, 0, 3, 3, 0, 3, 3, 0, 0],
  };

  static int _width(String c) => c == ':' ? 2 : 6;

  @override
  Widget build(BuildContext context) {
    final chars = value.split('').where(_glyphs.containsKey).toList();
    final columns =
        chars.fold(0, (w, c) => w + _width(c)) + 2 * (chars.length - 1);
    return Semantics(
      label: value,
      child: CustomPaint(
        size: Size(columns * unit, 9 * unit),
        painter: _Painter(
          chars,
          unit,
          color ?? Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  final List<String> chars;
  final double unit;
  final Color color;
  const _Painter(this.chars, this.unit, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    var left = 0;
    for (final c in chars) {
      final w = PixelNumber._width(c);
      final rows = PixelNumber._glyphs[c]!;
      for (var y = 0; y < rows.length; y++) {
        for (var x = 0; x < w; x++) {
          if (rows[y] >> (w - 1 - x) & 1 == 1) {
            path.addRect(
              Rect.fromLTWH((left + x) * unit, y * unit, unit, unit),
            );
          }
        }
      }
      left += w + 2;
    }
    // Without anti-aliasing neighbouring pixels join without hairlines.
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.unit != unit ||
      old.color != color ||
      old.chars.join() != chars.join();
}
