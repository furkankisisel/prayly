import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import 'sky_phase.dart';

/// The colours of one prayer period in one palette.
@immutable
class SceneColors {
  final List<Color> sky;
  final Color wall;
  final Color shade;
  final Color dome;
  const SceneColors._(this.sky, this.wall, this.shade, this.dome);

  factory SceneColors.of(SkyPhase phase, AppPalette palette) {
    final tint = palette.tint;
    if (tint == null) {
      return SceneColors._(phase.stops, phase.wall, phase.shade, phase.dome);
    }
    final hue = HSLColor.fromColor(tint);

    /// The palette's hue at the same lightness, so day stays day.
    Color dye(Color c, double k) {
      final own = HSLColor.fromColor(c);
      final dyed = hue.withLightness(own.lightness).toColor();
      return Color.lerp(c, dyed, k * palette.strength)!;
    }

    final s = phase.stops;
    // The horizon keeps most of its own glow: it tells the time of day.
    return SceneColors._(
      [dye(s[0], 1), dye(s[1], .9), dye(s[2], .4)],
      dye(phase.wall, phase.darkSky ? .9 : .3),
      dye(phase.shade, phase.darkSky ? .9 : .4),
      phase.darkSky
          ? Color.lerp(dye(phase.dome, 1), palette.dome, .3)!
          : palette.dome!,
    );
  }

  /// All periods, for the home-screen widgets, which draw without Flutter.
  static Map<String, List<int>> export(AppPalette palette) => {
    for (final p in SkyPhase.values)
      p.name: [for (final c in SceneColors.of(p, palette)._all) c.toARGB32()],
  };

  List<Color> get _all => [...sky, wall, shade, dome];

  @override
  bool operator ==(Object other) =>
      other is SceneColors && other._all.toString() == _all.toString();

  @override
  int get hashCode => Object.hashAll(_all);
}
