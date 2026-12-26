import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_palette.dart';

abstract final class AppColors {
  /// Lamp light. Lit windows, stars and the Kaaba marker keep it in every
  /// palette.
  static const lamp = Color(0xFFF7B239);
}

/// Meaning-bearing colours that Material's scheme has no slot for.
@immutable
class PrayerColors extends ThemeExtension<PrayerColors> {
  final Color onTime;
  final Color congregation;
  final Color qada;
  final Color empty;
  const PrayerColors({
    required this.onTime,
    required this.congregation,
    required this.qada,
    required this.empty,
  });

  static const light = PrayerColors(
    onTime: Color(0xFF2F6FB5),
    congregation: Color(0xFF1B7A55),
    qada: Color(0xFFB0561C),
    empty: Color(0xFFDCE3F0),
  );
  static const dark = PrayerColors(
    onTime: Color(0xFF7FB8F5),
    congregation: Color(0xFF5FD3A0),
    qada: Color(0xFFF09A5F),
    empty: Color(0xFF232C47),
  );

  static PrayerColors of(BuildContext c) =>
      Theme.of(c).extension<PrayerColors>()!;

  @override
  PrayerColors copyWith({
    Color? onTime,
    Color? congregation,
    Color? qada,
    Color? empty,
  }) => PrayerColors(
    onTime: onTime ?? this.onTime,
    congregation: congregation ?? this.congregation,
    qada: qada ?? this.qada,
    empty: empty ?? this.empty,
  );

  @override
  PrayerColors lerp(PrayerColors? other, double t) => other == null
      ? this
      : PrayerColors(
          onTime: Color.lerp(onTime, other.onTime, t)!,
          congregation: Color.lerp(congregation, other.congregation, t)!,
          qada: Color.lerp(qada, other.qada, t)!,
          empty: Color.lerp(empty, other.empty, t)!,
        );
}

abstract final class AppTheme {
  /// Numerals and short display text only; never for sentences.
  /// Times, counts and levels: figures that must be read at a glance.
  static TextStyle figures({required double size, Color? color}) =>
      GoogleFonts.figtree(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w700,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Wordmark only; its digits are hard to tell apart, so
  /// numbers use [figures] or `PixelNumber`.
  static TextStyle pixel({
    required double size,
    Color? color,
    FontWeight weight = FontWeight.w600,
  }) => GoogleFonts.pixelifySans(
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: 1,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static ThemeData light(AppPalette p) =>
      _scheme(p, p.light, Brightness.light, p.light.page, p.light.card);
  static ThemeData dark(AppPalette p) =>
      _scheme(p, p.dark, Brightness.dark, p.dark.page, p.dark.card);

  /// Black page, so unlit pixels stay off; cards keep a hint of the palette.
  static ThemeData amoled(AppPalette p) => _scheme(
    p,
    p.dark,
    Brightness.dark,
    Colors.black,
    Color.lerp(p.dark.card, Colors.black, .3)!,
  );

  static ThemeData _scheme(
    AppPalette palette,
    PaletteTones t,
    Brightness brightness,
    Color page,
    Color card,
  ) => _build(
    ColorScheme.fromSeed(
      seedColor: palette.light.primary,
      brightness: brightness,
      primary: t.primary,
      onPrimary: t.onPrimary,
      secondary: t.accent,
      onSecondary: t.onAccent,
      secondaryContainer: t.accentSoft,
      onSecondaryContainer: t.onAccentSoft,
      surface: page,
      onSurface: t.ink,
      onSurfaceVariant: t.inkSoft,
      surfaceContainerLowest: card,
      surfaceContainer: card,
      surfaceContainerHigh: t.raised,
      outlineVariant: t.line,
    ),
    (brightness == Brightness.dark ? PrayerColors.dark : PrayerColors.light)
        .copyWith(empty: t.empty),
    PaletteTheme(palette),
  );

  static ThemeData _build(
    ColorScheme scheme,
    PrayerColors prayer,
    PaletteTheme palette,
  ) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    // Material's tracking is tuned for Roboto and looks loose on Figtree.
    final plain = GoogleFonts.figtreeTextTheme(base.textTheme);
    final text = plain.copyWith(
      bodyLarge: plain.bodyLarge?.copyWith(letterSpacing: 0),
      bodyMedium: plain.bodyMedium?.copyWith(letterSpacing: 0),
      bodySmall: plain.bodySmall?.copyWith(letterSpacing: .1),
      headlineSmall: GoogleFonts.figtree(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -.3,
        color: scheme.onSurface,
      ),
      titleLarge: GoogleFonts.figtree(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -.2,
        color: scheme.onSurface,
      ),
      titleMedium: GoogleFonts.figtree(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      extensions: [prayer, palette],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.headlineSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        indicatorColor: scheme.secondaryContainer,
        elevation: 0,
        height: 68,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected)
                ? scheme.onSecondaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => GoogleFonts.figtree(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
          textStyle: text.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: text.titleMedium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
    );
  }
}
