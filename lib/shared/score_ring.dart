import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'art/day_arc.dart';

/// De dagboog in het klein, met de tijd eronder: hetzelfde beeld op het welkomscherm en de deelkaart als op Vandaag.
/// (Bewust geen ring met een score erin: dat is het beeld van andere apps.)
class MiniArc extends StatelessWidget {
  const MiniArc({super.key, required this.time, required this.hour, required this.score, this.scores, this.color = Colors.white, this.height = 150});

  final String time;

  /// Uur als getal (18,5 = 18:30), voor de plek van de zon.
  final double hour;
  final int score;

  /// Uur → score. Zonder gegevens een rustige heuvel rond [hour].
  final Map<int, int>? scores;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final map = scores ?? {for (var h = arcFrom.round(); h < arcTo; h++) h: (score - (h + 0.5 - hour).abs() * 7).round().clamp(30, 100)};
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, c) => Stack(alignment: Alignment.bottomCenter, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: still ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (_, p, _) => CustomPaint(
              size: Size(c.maxWidth, height),
              painter: DayArcPainter(
                scores: map,
                marker: ((hour - arcFrom) / (arcTo - arcFrom)).clamp(0.0, 1.0),
                now: null,
                progress: p,
                labelStyle: TextStyle(fontFamily: RwFonts.body, fontSize: 11, fontWeight: FontWeight.w600, color: color.withValues(alpha: 0.7)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(time,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                    fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: height * 0.36, fontWeight: FontWeight.w800, height: 1, letterSpacing: -1, color: color)),
          ),
        ]),
      ),
    );
  }
}
