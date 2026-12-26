import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Ring met de tijd per zone, die zich bij openen rondom vult. In het midden het grootste deel (bijv. "71% rustig").
class ZonesDonut extends StatelessWidget {
  const ZonesDonut({super.key, required this.seconds, required this.colors, required this.center, required this.caption, this.size = 108});
  final List<double> seconds;
  final List<Color> colors;
  final String center, caption;
  final double size;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => CustomPaint(painter: _DonutPainter(seconds, colors, t), child: child),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(center, style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, fontSize: 20, height: 1.1, letterSpacing: -0.8)),
            Text(caption, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
          ]),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.seconds, this.colors, this.t);
  final List<double> seconds;
  final List<Color> colors;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = RwColors.surfaceHigh;
    canvas.drawArc(rect, 0, math.pi * 2, false, base);
    final total = seconds.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;
    var start = -math.pi / 2;
    final sweepAll = math.pi * 2 * t;
    for (var i = 0; i < seconds.length; i++) {
      final sweep = seconds[i] / total * sweepAll;
      if (sweep <= 0) continue;
      // Klein gaatje tussen de stukken, zodat je ze apart ziet.
      final gap = seconds[i] / total > 0.03 ? 0.03 : 0.0;
      canvas.drawArc(rect, start + gap / 2, math.max(0, sweep - gap), false, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = colors[i % colors.length]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => old.t != t || old.seconds != seconds;
}
