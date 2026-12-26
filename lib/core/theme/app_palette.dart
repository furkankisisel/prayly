import 'package:flutter/material.dart';

/// One brightness of a palette. The rest of the scheme is derived.
class PaletteTones {
  final Color primary;
  final Color onPrimary;

  /// Progress, the selected tab and other warm highlights.
  final Color accent;
  final Color onAccent;
  final Color accentSoft;
  final Color onAccentSoft;
  final Color page;
  final Color card;
  final Color raised;
  final Color line;
  final Color ink;
  final Color inkSoft;

  /// The unfilled part of bars and calendars.
  final Color empty;
  const PaletteTones({
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.page,
    required this.card,
    required this.raised,
    required this.line,
    required this.ink,
    required this.inkSoft,
    required this.empty,
  });
}

/// Colour themes. The name is stored, so never rename one.
enum AppPalette {
  /// Lamp amber on a night-blue sky, as on the splash screen.
  kandil(
    light: PaletteTones(
      primary: Color(0xFF2F3F8F),
      onPrimary: Colors.white,
      accent: Color(0xFF9A5B00),
      onAccent: Colors.white,
      accentSoft: Color(0xFFFFE3B0),
      onAccentSoft: Color(0xFF3B2300),
      page: Color(0xFFEFF3FA),
      card: Colors.white,
      raised: Color(0xFFE6ECF7),
      line: Color(0xFFD5DDEC),
      ink: Color(0xFF131A30),
      inkSoft: Color(0xFF55607C),
      empty: Color(0xFFDCE3F0),
    ),
    dark: PaletteTones(
      primary: Color(0xFFAEBBFF),
      onPrimary: Color(0xFF101B52),
      accent: Color(0xFFF7B239),
      onAccent: Color(0xFF2C1A00),
      accentSoft: Color(0xFF4A3410),
      onAccentSoft: Color(0xFFFFE3B0),
      page: Color(0xFF0A0F1F),
      card: Color(0xFF141B30),
      raised: Color(0xFF222840),
      line: Color(0xFF27304B),
      ink: Color(0xFFEDF1FC),
      inkSoft: Color(0xFFA5B0CC),
      empty: Color(0xFF232C47),
    ),
  ),

  /// Cobalt and turquoise of Iznik tiles.
  cini(
    tint: Color(0xFF0E8FA8),
    strength: .62,
    dome: Color(0xFF12808F),
    light: PaletteTones(
      primary: Color(0xFF0D4F86),
      onPrimary: Colors.white,
      accent: Color(0xFF00707C),
      onAccent: Colors.white,
      accentSoft: Color(0xFFBDECEE),
      onAccentSoft: Color(0xFF00363D),
      page: Color(0xFFEBF5F7),
      card: Colors.white,
      raised: Color(0xFFDDEDF1),
      line: Color(0xFFC9DFE5),
      ink: Color(0xFF0B2230),
      inkSoft: Color(0xFF48636F),
      empty: Color(0xFFD2E5EA),
    ),
    dark: PaletteTones(
      primary: Color(0xFF8CC8FF),
      onPrimary: Color(0xFF00305A),
      accent: Color(0xFF4FD3D3),
      onAccent: Color(0xFF00302F),
      accentSoft: Color(0xFF0F454B),
      onAccentSoft: Color(0xFFBDF3F2),
      page: Color(0xFF06141C),
      card: Color(0xFF0D222D),
      raised: Color(0xFF17303C),
      line: Color(0xFF1C3B48),
      ink: Color(0xFFE6F4F8),
      inkSoft: Color(0xFF9CB9C4),
      empty: Color(0xFF1A3642),
    ),
  ),

  /// Deep green with brass.
  zumrut(
    tint: Color(0xFF1E9466),
    strength: .6,
    dome: Color(0xFF2C8A60),
    light: PaletteTones(
      primary: Color(0xFF14603F),
      onPrimary: Colors.white,
      accent: Color(0xFF7F5F00),
      onAccent: Colors.white,
      accentSoft: Color(0xFFF2E2A6),
      onAccentSoft: Color(0xFF322500),
      page: Color(0xFFEDF5F0),
      card: Colors.white,
      raised: Color(0xFFDFEDE5),
      line: Color(0xFFCBDFD4),
      ink: Color(0xFF0E241A),
      inkSoft: Color(0xFF4B6558),
      empty: Color(0xFFD4E6DC),
    ),
    dark: PaletteTones(
      primary: Color(0xFF86DDB0),
      onPrimary: Color(0xFF00391F),
      accent: Color(0xFFE5C158),
      onAccent: Color(0xFF2E2300),
      accentSoft: Color(0xFF423710),
      onAccentSoft: Color(0xFFF7E7AE),
      page: Color(0xFF07140F),
      card: Color(0xFF0F231B),
      raised: Color(0xFF1A3027),
      line: Color(0xFF203C30),
      ink: Color(0xFFE8F5EE),
      inkSoft: Color(0xFF9DBBAC),
      empty: Color(0xFF1C362B),
    ),
  ),

  /// Rose garden at dusk.
  gul(
    tint: Color(0xFFD0507F),
    strength: .5,
    dome: Color(0xFFA9446B),
    light: PaletteTones(
      primary: Color(0xFF93294F),
      onPrimary: Colors.white,
      accent: Color(0xFFA8441F),
      onAccent: Colors.white,
      accentSoft: Color(0xFFFFDCCB),
      onAccentSoft: Color(0xFF3D1200),
      page: Color(0xFFFAF0F3),
      card: Colors.white,
      raised: Color(0xFFF3E1E7),
      line: Color(0xFFE9CFD8),
      ink: Color(0xFF2B101B),
      inkSoft: Color(0xFF74515F),
      empty: Color(0xFFEFDAE1),
    ),
    dark: PaletteTones(
      primary: Color(0xFFFFAAC6),
      onPrimary: Color(0xFF560D2C),
      accent: Color(0xFFFFA07A),
      onAccent: Color(0xFF3F1200),
      accentSoft: Color(0xFF552616),
      onAccentSoft: Color(0xFFFFDCCB),
      page: Color(0xFF180A11),
      card: Color(0xFF28131E),
      raised: Color(0xFF361E2A),
      line: Color(0xFF452837),
      ink: Color(0xFFFBECF1),
      inkSoft: Color(0xFFCCA6B5),
      empty: Color(0xFF3E2231),
    ),
  ),

  /// Saffron and desert sand.
  safran(
    tint: Color(0xFFD98A2B),
    strength: .72,
    dome: Color(0xFFB9701F),
    light: PaletteTones(
      primary: Color(0xFF7A3E0C),
      onPrimary: Colors.white,
      accent: Color(0xFF925700),
      onAccent: Colors.white,
      accentSoft: Color(0xFFFFDDA6),
      onAccentSoft: Color(0xFF3A2100),
      page: Color(0xFFF9F2E6),
      card: Color(0xFFFFFDF9),
      raised: Color(0xFFF1E5D1),
      line: Color(0xFFE5D5BB),
      ink: Color(0xFF2A1A0A),
      inkSoft: Color(0xFF6E5A42),
      empty: Color(0xFFECDFC9),
    ),
    dark: PaletteTones(
      primary: Color(0xFFFFC48A),
      onPrimary: Color(0xFF4A2300),
      accent: Color(0xFFFFB547),
      onAccent: Color(0xFF2F1B00),
      accentSoft: Color(0xFF50360D),
      onAccentSoft: Color(0xFFFFE3B5),
      page: Color(0xFF140E07),
      card: Color(0xFF231A0F),
      raised: Color(0xFF31261A),
      line: Color(0xFF3F3121),
      ink: Color(0xFFF8EFE2),
      inkSoft: Color(0xFFC6B299),
      empty: Color(0xFF382B1C),
    ),
  ),

  /// Grey marble; the lamps keep the only colour.
  mermer(
    tint: Color(0xFF808894),
    strength: .78,
    dome: Color(0xFF6A7482),
    light: PaletteTones(
      primary: Color(0xFF343C48),
      onPrimary: Colors.white,
      accent: Color(0xFF4A5462),
      onAccent: Colors.white,
      accentSoft: Color(0xFFDCE1E8),
      onAccentSoft: Color(0xFF1B212A),
      page: Color(0xFFF1F2F4),
      card: Colors.white,
      raised: Color(0xFFE5E7EB),
      line: Color(0xFFD6D9DF),
      ink: Color(0xFF171A1F),
      inkSoft: Color(0xFF5A616C),
      empty: Color(0xFFDFE2E7),
    ),
    dark: PaletteTones(
      primary: Color(0xFFD5DBE5),
      onPrimary: Color(0xFF20262F),
      accent: Color(0xFFC3CBD8),
      onAccent: Color(0xFF1D232B),
      accentSoft: Color(0xFF373E49),
      onAccentSoft: Color(0xFFE6EAF1),
      page: Color(0xFF0E1013),
      card: Color(0xFF191C21),
      raised: Color(0xFF25292F),
      line: Color(0xFF30353D),
      ink: Color(0xFFF0F2F5),
      inkSoft: Color(0xFFACB3BF),
      empty: Color(0xFF2B3037),
    ),
  );

  final PaletteTones light;
  final PaletteTones dark;

  /// How the mosque scene is coloured; null keeps the original sky.
  final Color? tint;
  final double strength;
  final Color? dome;
  const AppPalette({
    required this.light,
    required this.dark,
    this.tint,
    this.strength = 0,
    this.dome,
  });
}

/// Tells the painted scenes which palette is active.
@immutable
class PaletteTheme extends ThemeExtension<PaletteTheme> {
  final AppPalette palette;
  const PaletteTheme(this.palette);

  static AppPalette of(BuildContext c) =>
      Theme.of(c).extension<PaletteTheme>()?.palette ?? AppPalette.kandil;

  @override
  PaletteTheme copyWith({AppPalette? palette}) =>
      PaletteTheme(palette ?? this.palette);

  @override
  PaletteTheme lerp(PaletteTheme? other, double t) =>
      t < .5 ? this : other ?? this;
}
