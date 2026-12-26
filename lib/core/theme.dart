import 'package:flutter/material.dart';

export 'film_theme.dart' show buildTheme;

/// De kleuren van Filmrol: bijna zwart, wit en één geel accent. De foto's geven de kleur, niet de vlakken.
class RwPalette {
  const RwPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.border,
    required this.text,
    required this.muted,
    required this.subtle,
    required this.bar,
    required this.spark,
    required this.good,
    required this.danger,
    required this.warning,
    required this.onText,
  });
  final Brightness brightness;

  /// Ondergrond, vlak (veld, keuze, blad) en het hogere vlak (tweede knop).
  final Color background, surface, surfaceHigh;

  /// Lijn tussen rijen.
  final Color border;
  final Color text, muted, subtle, bar;

  /// Het ene accent: alleen voor nu, het beste moment, een record en jouw plek.
  final Color spark;
  final Color good, danger, warning;

  /// Letters op een vlak in de tekstkleur (hoofdknop, gekozen stand).
  final Color onText;
}

/// Filmrol, de stijl van de hele app.
const rwFilm = RwPalette(
  brightness: Brightness.dark,
  background: Color(0xFF0A0A0A),
  surface: Color(0xFF1A1A19),
  surfaceHigh: Color(0xFF2A2A28),
  border: Color(0xFF2C2C2A),
  text: Color(0xFFFFFFFF),
  muted: Color(0xFFD0D0CC),
  subtle: Color(0xFFADADA8),
  bar: Color(0xFF3A3A37),
  spark: Color(0xFFF4FF61),
  good: Color(0xFF86DBA3),
  danger: Color(0xFFFF8A7A),
  warning: Color(0xFFFFC76B),
  onText: Color(0xFF0A0A0A),
);

/// Kleuren van de app. Altijd via deze namen, nooit een losse kleurcode in een scherm.
class RwColors {
  static RwPalette _p = rwFilm;
  static RwPalette get palette => _p;
  static void use(RwPalette p) => _p = p;
  static bool get isDark => _p.brightness == Brightness.dark;

  static Color get background => _p.background;
  static Color get surface => _p.surface;
  static Color get surfaceHigh => _p.surfaceHigh;
  static Color get border => _p.border;
  static Color get hairline => _p.border;

  /// Nadruk is wit. Tekst op een wit vlak: [accentDark].
  static Color get accent => _p.text;
  static Color get accentDeep => _p.text;
  static Color get accentLight => _p.text;
  static Color get accentDark => _p.onText;
  static Color get button => _p.text;

  /// Geel: alleen voor nu, het beste moment, een record en jouw plek.
  static Color get spark => _p.spark;

  static Color get text => _p.text;
  static Color get muted => _p.muted;
  static Color get subtle => _p.subtle;
  static Color get bar => _p.bar;
  static Color get good => _p.good;
  static Color get danger => _p.danger;
  static Color get warning => _p.warning;

  /// Wat nú gebeurt (opnemen, live delen).
  static Color get signal => _p.spark;
}

/// Cijfers even breed, zodat tijden en tempo's niet verspringen als ze veranderen.
const rwTnum = <FontFeature>[FontFeature.tabularFigures()];

/// Kleur per hartslagzone (1–5): van grijs via wit naar geel en rood. Het zonenummer staat er altijd bij.
Color rwZoneColor(int zone) => switch (zone) {
      1 => RwColors.bar,
      2 => RwColors.subtle,
      3 => RwColors.text,
      4 => RwColors.spark,
      5 => RwColors.danger,
      _ => RwColors.bar,
    };

/// Eén letterfamilie: Schibsted Grotesk (OFL, meegeleverd). Koppen en grote getallen medium, tekst gewoon.
class RwFonts {
  static const display = 'Schibsted';
  static const body = 'Schibsted';
}

class RwText {
  /// Kop boven een blok.
  static TextStyle get overline =>
      TextStyle(fontFamily: RwFonts.body, fontSize: 20, color: RwColors.text, fontWeight: FontWeight.w600, letterSpacing: -0.3, height: 1.2);

  /// Kop van een scherm of blad.
  static const title = TextStyle(fontFamily: RwFonts.display, fontSize: 30, fontWeight: FontWeight.w500, height: 1.08, letterSpacing: -1);

  /// Groot getal (afstand, tijd).
  static const number = TextStyle(fontFamily: RwFonts.display, fontSize: 32, fontWeight: FontWeight.w500, height: 1.05, letterSpacing: -1.2);

  /// Bijschrift onder een getal.
  static TextStyle get label => TextStyle(fontFamily: RwFonts.body, fontSize: 15, color: RwColors.subtle);

  /// Kop of getal in elke maat: hoe groter, hoe dichter de letters op elkaar.
  static TextStyle big(double size, {Color? color}) => TextStyle(
        fontFamily: RwFonts.display,
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: size > 60 ? 0.95 : 1.05,
        letterSpacing: -size * 0.045,
        color: color ?? RwColors.text,
      );
}

/// Eén hoek voor alles wat een vlak is. Rond blijven alleen: de startknop, schakelaars, gezichten en stippen.
class RwRadius {
  RwRadius._();
  static const double s = 4;
  static const double m = 4;
  static const double l = 4;
}
