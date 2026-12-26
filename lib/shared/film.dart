import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models/models.dart' show HourWeather;

/// De foto's van Filmrol. Alleen lopers van achteren, als silhouet of heel klein, en nooit een merklogo in beeld
/// (Pexels-licentie, zie docs/fotobronnen.md). [x] en [y] wijzen de loper aan, zodat die nooit onder de tekst valt.
enum Film {
  zon(0.47, 0.68, 1.15),
  goud(0.54, 0.50, 1.7),
  mist(0.42, 0.62, 1.8),
  winter(0.55, 0.53, 1.7),
  nat(0.52, 0.56, 1.1),
  nacht(0.38, 0.60, 1.0),
  bos(0.46, 0.60, 1.2),
  donker(0.47, 0.57, 1.0),
  baan(0.50, 0.62, 1.0, 'baanleeg'),
  baannacht(0.45, 0.45, 1.0),
  groep(0.52, 0.52, 1.0);

  const Film(this.x, this.y, this.zoom, [this._file]);
  final double x, y, zoom;
  final String? _file;
  String get asset => 'assets/film/${_file ?? name}.webp';

  /// Het beeld dat bij dit weer hoort.
  static Film forWeather(HourWeather? w, {bool golden = false}) {
    if (w == null) return zon;
    final c = w.weatherCode ?? 0;
    final rain = (c >= 51 && c <= 67) || (c >= 80 && c <= 99) || (w.precipitationProbability ?? 0) >= 50;
    final snow = (c >= 71 && c <= 77) || c == 85 || c == 86;
    if (snow || (w.feelsLike ?? w.temperature) <= 0) return w.isDay ? winter : donker;
    if (!w.isDay) return rain ? baannacht : nacht;
    if (rain) return nat;
    if (c == 45 || c == 48) return mist;
    if (golden) return goud;
    return c == 3 ? bos : zon;
  }
}

/// Een foto met de loper op [focus] (0 = boven, 1 = onder) van het vak.
class FilmPhoto extends StatelessWidget {
  const FilmPhoto(this.film, {super.key, this.focus = 0.42, this.zoom = true});
  final Film film;
  final double focus;
  final bool zoom;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        // Alle foto's zijn staand, ongeveer 2 bij 3. Eerst vullen, daarna inzoomen op de loper.
        const ratio = 1.42;
        var w = c.maxWidth;
        if (w * ratio < c.maxHeight) w = c.maxHeight / ratio;
        if (zoom) w *= film.zoom;
        final h = w * ratio;
        final left = (c.maxWidth / 2 - film.x * w).clamp(c.maxWidth - w, 0.0);
        final top = math.min(0.0, c.maxHeight * focus - film.y * h);
        final bg = RwColors.background;
        return ClipRect(
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: left,
              top: top,
              width: w,
              height: h,
              child: Image.asset(film.asset,
                  fit: BoxFit.cover, excludeFromSemantics: true, gaplessPlayback: true, errorBuilder: (_, _, _) => const SizedBox.shrink()),
            ),
            // Houdt de foto eerder op dan het vak, dan loopt hij uit in de ondergrond.
            if (top + h < c.maxHeight + 1)
              Positioned(
                left: 0,
                right: 0,
                top: top + h * 0.62,
                height: h * 0.38 + 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [bg.withValues(alpha: 0), bg])),
                ),
              ),
          ]),
        );
      });
}

/// Donker verloop over een foto: iets boven (klok en knoppen), en dekkend waar de tekst staat.
/// Onder de tekst minstens 60 procent zwart, zodat wit ook op een lichte lucht leesbaar blijft (WCAG 4,5:1).
class FilmScrim extends StatelessWidget {
  const FilmScrim({super.key, this.from = 0.45});

  /// Waar het verloop begint (deel van de hoogte).
  final double from;

  @override
  Widget build(BuildContext context) {
    final bg = RwColors.background;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.22, from, from + (1 - from) * 0.35, from + (1 - from) * 0.72, 1],
          colors: [bg.withValues(alpha: 0.62), bg.withValues(alpha: 0.06), bg.withValues(alpha: 0.08), bg.withValues(alpha: 0.6), bg.withValues(alpha: 0.88), bg],
        ),
      ),
    );
  }
}

/// Kop van een scherm: foto, daaronder groot het antwoord en één zin.
class FilmHero extends StatelessWidget {
  const FilmHero({
    super.key,
    required this.film,
    required this.title,
    this.sub,
    this.height = 340,
    this.size = 64,
    this.top,
    this.focus = 0.4,
    this.child,
  });
  final Film film;
  final String title;
  final String? sub;
  final double height, size, focus;

  /// Rij bovenaan (titel, terugknop, knoppen), onder de statusbalk.
  final Widget? top;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).top;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height + safe),
      child: Stack(children: [
        Positioned.fill(child: FilmPhoto(film, focus: focus)),
        const Positioned.fill(child: FilmScrim()),
        Padding(
          padding: EdgeInsets.fromLTRB(20, safe + 4, 20, 14),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height - 18),
            child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(height: 52, child: top),
              Padding(
                padding: EdgeInsets.only(top: height * 0.3),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: _title(context)),
                  if (sub != null) ...[
                    const SizedBox(height: 10),
                    Text(sub!, style: TextStyle(fontSize: 17, height: 1.4, color: RwColors.text)),
                  ],
                  ?child,
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _title(BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxWidth: title.contains(' ') && title.length > 9 ? MediaQuery.sizeOf(context).width - 40 : double.infinity),
        child: Text(title, style: RwText.big(size), textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15)),
      );
}

/// Getallen naast elkaar: groot het getal, klein eronder wat het is.
class FilmFacts extends StatelessWidget {
  const FilmFacts(this.facts, {super.key, this.size = 30});
  final List<(String label, String value)> facts;
  final double size;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final (i, f) in facts.indexed) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(f.$2, maxLines: 1, style: RwText.big(size))),
              const SizedBox(height: 4),
              Text(f.$1, style: RwText.label),
            ]),
          ),
        ],
      ]);
}

/// Rij in een lijst: naam, eventueel uitleg eronder, rechts een waarde of een pijl. Een dunne lijn eronder, geen kader.
class FilmRow extends StatelessWidget {
  const FilmRow({super.key, required this.title, this.sub, this.value, this.leading, this.trailing, this.onTap, this.highlight = false});
  final String title;
  final String? sub, value;
  final Widget? leading, trailing;
  final VoidCallback? onTap;

  /// Geel: alleen voor jouw plek, een record of het beste moment.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final number = value != null && RegExp(r'\d').hasMatch(value!) && onTap == null;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: RwColors.border))),
        child: Row(children: [
          if (leading != null) ...[leading!, const SizedBox(width: 14)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: highlight ? RwColors.spark : RwColors.text)),
              if (sub != null) Padding(padding: const EdgeInsets.only(top: 3), child: Text(sub!, style: TextStyle(fontSize: 15, height: 1.35, color: RwColors.subtle))),
            ]),
          ),
          if (value != null) ...[
            const SizedBox(width: 12),
            Text(value!,
                style: TextStyle(fontSize: number ? 22 : 16, fontWeight: FontWeight.w500, letterSpacing: number ? -0.6 : 0, color: highlight ? RwColors.spark : RwColors.text)),
          ],
          if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (onTap != null && trailing == null) ...[const SizedBox(width: 6), Icon(Icons.chevron_right, size: 22, color: RwColors.subtle)],
        ]),
      ),
    );
  }
}
