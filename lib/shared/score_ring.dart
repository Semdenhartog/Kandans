import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Het weercijfer als ring die zich vult: één herkenbaar beeld op Vandaag, het welkomscherm en de deelkaart.
class ScoreRing extends StatelessWidget {
  const ScoreRing({super.key, required this.score, required this.color, required this.track, this.size = 52, this.textColor});
  final int score;
  final Color color, track;
  final Color? textColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? score.toDouble() : 0, end: score.toDouble()),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (_, v, _) => Stack(alignment: Alignment.center, children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: v / 100,
              strokeWidth: size * 0.085,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: track,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size * 0.2),
            child: FittedBox(
              child: Text('${v.round()}',
                  style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w800, fontSize: 22, height: 1, color: textColor ?? color)),
            ),
          ),
        ]),
      ),
    );
  }
}
