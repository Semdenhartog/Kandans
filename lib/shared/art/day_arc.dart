import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Het beeldmerk van Kadans: je dag als boog, van vroeg (links) tot laat (rechts).
/// Hoe beter het uur, hoe dikker en goudener. De zon staat op het gekozen moment.
const arcGold = Color(0xFFFFFFFF);
const arcGoldDeep = Color(0xFFFFFFFF);
const arcInk = Color(0xFF1A1A19);

/// De boog loopt van 05:00 tot 23:00 (de uren waarop Kadans adviseert).
const arcFrom = 5.0, arcTo = 23.0;

/// Kleur van de lucht op het gekozen moment: je ziet hoe het er dan buiten uitziet.
enum SkyKind { night, golden, clear, cloudy, rain, snow }

SkyKind skyFor({required int? code, required bool isDay, required bool golden}) {
  final c = code ?? 0;
  if ((c >= 71 && c <= 77) || c == 85 || c == 86) return isDay ? SkyKind.snow : SkyKind.night;
  if ((c >= 51 && c <= 67) || (c >= 80 && c <= 82) || c >= 95) return isDay ? SkyKind.rain : SkyKind.night;
  if (golden) return SkyKind.golden;
  if (!isDay) return SkyKind.night;
  return c >= 3 ? SkyKind.cloudy : SkyKind.clear;
}

/// Drie kleuren van boven naar onder. Overal donker genoeg voor witte tekst.
List<Color> skyColors(SkyKind k) => switch (k) {
      SkyKind.night => const [Color(0xFF0A0A0A), Color(0xFF111A33), Color(0xFF27305A)],
      SkyKind.golden => const [Color(0xFF1D1836), Color(0xFF6B2F4A), Color(0xFFFFFFFF)],
      SkyKind.clear => const [Color(0xFF0B2A52), Color(0xFF17508A), Color(0xFF2F74AE)],
      SkyKind.cloudy => const [Color(0xFF2A2A28), Color(0xFF33424F), Color(0xFF4F6070)],
      SkyKind.rain => const [Color(0xFF0F1A26), Color(0xFF20384C), Color(0xFF365467)],
      SkyKind.snow => const [Color(0xFF26364A), Color(0xFF45607C), Color(0xFF5F7B96)],
    };

/// Plek op de boog (0 = links, 1 = rechts) van een tijd.
double arcT(DateTime t) => ((t.hour + t.minute / 60 - arcFrom) / (arcTo - arcFrom)).clamp(0.0, 1.0);

/// Het uur onder je vinger, of null als je ver buiten de boog zit.
double? arcHourAt(Offset p, Size size) {
  final g = _Geo(size);
  final d = p - g.center;
  if (d.distance < g.r * 0.45) return null;
  var a = math.atan2(d.dy, d.dx); // boven = negatief
  if (a > 0) a = d.dx < 0 ? -math.pi : 0;
  return arcFrom + (a + math.pi) / math.pi * (arcTo - arcFrom);
}

class _Geo {
  _Geo(Size s)
      : r = math.min(s.width / 2 - 22, s.height - 44),
        center = Offset(s.width / 2, s.height - 24);
  final double r;
  final Offset center;
  Offset at(double t, [double extra = 0]) {
    final a = math.pi + math.pi * t;
    return center + Offset(math.cos(a), math.sin(a)) * (r + extra);
  }
}

class DayArcPainter extends CustomPainter {
  const DayArcPainter({required this.scores, required this.marker, required this.now, required this.progress, required this.labelStyle});

  /// Uur → score (0–100). Uren zonder score (voorbij of buiten je looptijden) blijven een dun lijntje.
  final Map<int, int> scores;

  /// Plek van de zon en van nu (null = niet op deze dag).
  final double marker;
  final double? now;

  /// 0–1: de boog tekent zich in van ochtend naar avond.
  final double progress;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Geo(size);
    final rect = Rect.fromCircle(center: g.center, radius: g.r);
    const hours = arcTo - arcFrom;
    const step = math.pi / hours;
    const gap = 0.022;
    for (var i = 0; i < hours; i++) {
      final shown = ((progress * hours) - i).clamp(0.0, 1.0);
      if (shown <= 0) break;
      final s = scores[(arcFrom + i).round()];
      final q = s == null ? 0.0 : ((s - 35) / 57).clamp(0.0, 1.0);
      canvas.drawArc(
        rect,
        math.pi + step * i + gap,
        (step - gap * 2) * shown,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.butt
          ..strokeWidth = s == null ? 3 : 6 + 12 * q * q
          ..color = s == null ? Colors.white.withValues(alpha: 0.22) : Color.lerp(Colors.white.withValues(alpha: 0.38), arcGold, q * q)!,
      );
    }
    // Drie vaste ankers, zodat je de boog als klok leest.
    for (final h in const [6, 12, 18]) {
      if (((h - arcFrom) / hours - marker).abs() < 0.07) continue; // niet onder de zon
      final p = g.at((h - arcFrom) / hours, -24);
      final tp = TextPainter(text: TextSpan(text: '$h', style: labelStyle), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
    final n = now;
    if (n != null) canvas.drawCircle(g.at(n, 15), 3, Paint()..color = Colors.white);
    // De zon: gloed, schijf, lichte rand.
    final sun = g.at(marker * progress);
    canvas.drawCircle(sun, 30, Paint()
      ..color = arcGold.withValues(alpha: 0.42)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16));
    canvas.drawCircle(sun, 15, Paint()..color = Colors.white);
    canvas.drawCircle(
        sun,
        12,
        Paint()
          ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [arcGold, arcGoldDeep])
              .createShader(Rect.fromCircle(center: sun, radius: 12)));
  }

  @override
  bool shouldRepaint(DayArcPainter o) =>
      o.marker != marker || o.progress != progress || o.now != now || !identical(o.scores, scores) || o.labelStyle != labelStyle;
}
