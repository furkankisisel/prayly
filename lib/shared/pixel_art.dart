import 'package:flutter/material.dart';

/// Small pictures drawn pixel by pixel, 12 by 12. Each letter is a colour in
/// [_ink]; a dot is transparent.
enum Sprite {
  rug('''
..rrrrrrrr..
..rmmmmmmr..
..rmmyymmr..
..rmyyyymr..
..rmyccymr..
..rmyccymr..
..rmyccymr..
..rmyccymr..
..rmmmmmmr..
..rrrrrrrr..
..y.yyyy.y..
............'''),
  flame('''
......r.....
.....rr.....
....rrrr....
....rrrrr...
..r.rroorr..
.rrrrooorr..
.rroooyorrr.
.rrooyyoorr.
.rrooyyyorr.
.rrooywyorr.
..rrowworr..
...rrrrrr...'''),
  calendar('''
..s......s..
.rsrrrrrrsr.
.rrrrrrrrrr.
.wwwwwwwwww.
.wwwwwwwwgw.
.wwwwwwwggw.
.wgwwwwggww.
.wggwwggwww.
.wwggggwwww.
.wwwggwwwww.
.wwwwwwwwww.
............'''),
  people('''
....wwww....
....nnnn....
.ww.nnnn.ww.
.nn.bbbb.nn.
.nnbbbbbbnn.
.ggbbbbbbmm.
gggbbbbbbmmm
gggbbbbbbmmm
gggbbbbbbmmm
gggbbbbbbmmm
ggg.bbbb.mmm
............'''),
  sunrise('''
.....yy.....
.y...yy...y.
..y......y..
....yyyy....
...yywwyy...
y.yywwwwyy.y
y.ywwwwwwy.y
..ywwwwwwy..
oooooooooooo
.rrrrrrrrrr.
...oooooo...
............'''),
  mapPin('''
...rrrrrr...
..rrrrrrrr..
..rrwwwwrr..
..rrwwwwrr..
..rrwwwwrr..
..rrrrrrrr..
...rrrrrr...
....rrrr....
.ggg.rr.ggg.
.gggg..gggg.
..gggggggg..
............'''),
  mosque('''
.....yy.....
y....cc....y
w...cccc...w
w..cccccc..w
w.cccccccc.w
w.cccccccc.w
wwwwwwwwwwww
wywwwoowwwyw
wywwooooowyw
wwwwoyyowwww
wwwwoyyowwww
ssssoyyossss'''),
  minbar('''
........yy..
.......gggg.
......gggggg
.......o..o.
.......o..o.
......oooooo
.....yyooooo
....yyoooooo
...yyoooobbo
..yyooooobbo
.yyoooooobbo
............'''),
  hourglass('''
..oooooooo..
..oooooooo..
...w....w...
...wyyyyw...
....wyyw....
.....yy.....
....w.yw....
...w..y.w...
...wyyyyw...
..oooooooo..
..oooooooo..
............'''),
  crescent('''
....yyyy....
..yyyy......
.yyyy...ww..
.yyy....ww..
yyyy........
yyyy........
yyyy........
yyyyy.....y.
.yyyyy..yyy.
.yyyyyyyyyy.
..yyyyyyyy..
....yyyy....'''),
  clock('''
...oooooo...
..owwwwwwo..
.owwwkwwwwo.
owwwwkwwwwwo
owwwwkwwwwwo
owwwwkkkkwwo
owwwwwwwwwwo
owwwwwwwwwwo
.owwwwwwwwo.
..owwwwwwo..
...oooooo...
............'''),
  shield('''
ssssssssssss
sbbbbbccccss
sbbbbbccccws
sbbbbbcccwws
sbwbbbccwwcs
sbwwbbcwwccs
sbbwwbwwcccs
.sbbwwwcccs.
.sbbbwccccs.
..sbbbcccs..
...sbbccs...
....ssss....'''),
  lock('''
...ssssss...
..ss....ss..
..ss....ss..
..ss....ss..
.oooooooooo.
.oooooooooo.
.ooookkoooo.
.ooookkoooo.
.oooookoooo.
.oooooooooo.
.oooooooooo.
............''');

  final String rows;
  const Sprite(this.rows);
}

const _ink = {
  'r': Color(0xFFD9483B),
  'o': Color(0xFFEE8A2E),
  'y': Color(0xFFFFCE5C),
  'w': Color(0xFFFFF6E2),
  's': Color(0xFFAAB7CC),
  'k': Color(0xFF2A3046),
  'b': Color(0xFF3E7FD0),
  'c': Color(0xFF39A7B5),
  'g': Color(0xFF3FA66B),
  'm': Color(0xFF8E4FA8),
  'n': Color(0xFFE0A878),
};

/// Paints [s] into a 12-cell square at [at]. With [faded] set it is
/// drawn in shades of that one colour, for things not earned yet.
void paintSprite(
  Canvas canvas,
  Sprite s,
  Offset at,
  double cell, {
  Color? faded,
}) {
  final paint = Paint()..isAntiAlias = false;
  final rows = s.rows.split('\n');
  for (var y = 0; y < rows.length; y++) {
    for (var x = 0; x < rows[y].length; x++) {
      final color = _ink[rows[y][x]];
      if (color == null) continue;
      paint.color = faded == null
          ? color
          : Color.lerp(faded, Colors.white, color.computeLuminance() * .55)!;
      canvas.drawRect(_snap(at, x, y, cell), paint);
    }
  }
}

/// Cell edges are rounded the same way on both sides, so no seams appear.
Rect _snap(Offset at, int x, int y, double cell) => Rect.fromLTRB(
  at.dx + x * cell,
  at.dy + y * cell,
  at.dx + (x + 1) * cell + .02,
  at.dy + (y + 1) * cell + .02,
);

class PixelIcon extends StatelessWidget {
  final Sprite sprite;

  /// Use a multiple of 12 for square, even pixels.
  final double size;

  /// Draws it in shades of this colour.
  final Color? faded;
  const PixelIcon(this.sprite, {super.key, this.size = 24, this.faded});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _SpritePainter(sprite, faded),
    ),
  );
}

class _SpritePainter extends CustomPainter {
  final Sprite sprite;
  final Color? faded;
  const _SpritePainter(this.sprite, this.faded);

  @override
  void paint(Canvas canvas, Size size) =>
      paintSprite(canvas, sprite, Offset.zero, size.width / 12, faded: faded);

  @override
  bool shouldRepaint(_SpritePainter old) =>
      old.sprite != sprite || old.faded != faded;
}

/// The metal of a badge: light edge, body, dark edge, field behind the sprite.
typedef Metal = ({Color light, Color body, Color dark, Color field});

const _metals = <Metal>[
  (
    light: Color(0xFFF3B98A),
    body: Color(0xFFC67B45),
    dark: Color(0xFF7E4520),
    field: Color(0xFF3B2233),
  ),
  (
    light: Color(0xFFF4F7FC),
    body: Color(0xFFAEBACD),
    dark: Color(0xFF66728A),
    field: Color(0xFF222D4A),
  ),
  (
    light: Color(0xFFFFEDA8),
    body: Color(0xFFF2B233),
    dark: Color(0xFF9C6410),
    field: Color(0xFF1B2A57),
  ),
  (
    light: Color(0xFFE6FDFF),
    body: Color(0xFF6FD6EA),
    dark: Color(0xFF2A86A6),
    field: Color(0xFF1D2560),
  ),
];

/// An eight-pointed star medallion, the two overlapping squares of Seljuk and
/// Ottoman tiles. [tier] 0 is not earned yet, 1..4 are bronze to diamond.
class PixelMedal extends StatelessWidget {
  static const cells = 24;

  final int tier;
  final Sprite? sprite;

  /// Drawn in the middle in place of a sprite.
  final String? text;

  /// Use a multiple of 24 for square, even pixels.
  final double size;
  const PixelMedal({
    super.key,
    required this.tier,
    this.sprite,
    this.text,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final locked = (
      light: scheme.outlineVariant,
      body: scheme.surfaceContainerHigh,
      dark: scheme.outlineVariant,
      field: scheme.surfaceContainerHigh,
    );
    final metal = tier == 0 ? locked : _metals[tier - 1];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MedalPainter(
            metal,
            sprite,
            tier == 0
                ? Color.lerp(
                    scheme.surfaceContainerHigh,
                    scheme.onSurfaceVariant,
                    .6,
                  )
                : null,
            shine: tier > 0,
          ),
          child: text == null
              ? null
              : Center(
                  child: MediaQuery.withNoTextScaling(
                    child: Text(
                      text!,
                      style: TextStyle(
                        fontSize: size * (text!.length > 2 ? .24 : .32),
                        height: 1,
                        fontWeight: FontWeight.w800,
                        color: tier == 0
                            ? scheme.onSurfaceVariant
                            : metal.light,
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _MedalPainter extends CustomPainter {
  final Metal metal;
  final Sprite? sprite;
  final Color? faded;
  final bool shine;
  const _MedalPainter(
    this.metal,
    this.sprite,
    this.faded, {
    required this.shine,
  });

  /// How deep a cell lies inside the star; below zero is outside.
  static double _depth(double x, double y) {
    final ax = x.abs(), ay = y.abs();
    final square = 8.5 - (ax > ay ? ax : ay);
    final diamond = (12 - (ax + ay)) / 1.3;
    return square > diamond ? square : diamond;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / PixelMedal.cells;
    final paint = Paint()..isAntiAlias = false;
    for (var r = 0; r < PixelMedal.cells; r++) {
      for (var c = 0; c < PixelMedal.cells; c++) {
        final x = c - 11.5, y = r - 11.5;
        final d = _depth(x, y);
        if (d < 0) continue;
        // Light falls from the top left.
        final lit = x + y < 0;
        paint.color = d < 1
            ? (lit ? metal.body : metal.dark)
            : d < 2
            ? (lit ? metal.light : metal.body)
            : metal.field;
        canvas.drawRect(_snap(Offset.zero, c, r, cell), paint);
      }
    }
    if (shine) {
      paint.color = Colors.white;
      for (final (c, r) in const [(5, 4), (4, 5), (5, 5)]) {
        canvas.drawRect(_snap(Offset.zero, c, r, cell), paint);
      }
    }
    if (sprite != null) {
      paintSprite(
        canvas,
        sprite!,
        Offset(cell * 6, cell * 6),
        cell,
        faded: faded,
      );
    }
  }

  @override
  bool shouldRepaint(_MedalPainter old) =>
      old.metal != metal || old.sprite != sprite || old.faded != faded;
}
