import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../domain/start_time_scoring.dart';
import 'package:runwise/core/motion.dart';

/// Dag in woorden: Vandaag, Morgen of de datum.
String dayLabel(DateTime t) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'Vandaag';
  if (diff == 1) return 'Morgen';
  return Fmt.date(t);
}

/// Wat de staafjes laten zien.
enum HourMetric { score, temp, rain }

/// Hoogte (0–1) en getal boven het staafje voor [m].
(double, String) hourValue(StartTimeScore s, HourMetric m) {
  final w = s.weather;
  return switch (m) {
    HourMetric.score => (s.score.clamp(5, 100) / 100.0, '${s.score}'),
    HourMetric.temp => ((((w.feelsLike ?? w.temperature) + 5) / 35).clamp(0.05, 1.0).toDouble(), '${(w.feelsLike ?? w.temperature).round()}°'),
    HourMetric.rain => (
        [(w.precipitationProbability ?? 0) / 100, (w.precipitation ?? 0) / 3].reduce((a, b) => a > b ? a : b).clamp(0.04, 1.0).toDouble(),
        '${(w.precipitationProbability ?? 0).round()}%'
      ),
  };
}

class HourBars extends StatefulWidget {
  const HourBars({
    required this.scores,
    required this.best,
    required this.selected,
    required this.onTap,
    this.metric = HourMetric.score,
  });

  final HourMetric metric;

  final List<StartTimeScore> scores;
  final StartTimeScore best;
  final DateTime selected;
  final ValueChanged<StartTimeScore> onTap;

  @override
  State<HourBars> createState() => HourBarsState();
}

class HourBarsState extends State<HourBars> {
  int _last = -1;

  /// Tikken of slepen: het uur onder je vinger wordt gekozen, met een tikje per uur.
  void _scrub(double dx, double step) {
    final scores = widget.scores;
    if (scores.isEmpty) return;
    final i = (dx / step).floor().clamp(0, scores.length - 1);
    if (i == _last) return;
    _last = i;
    HapticFeedback.selectionClick();
    widget.onTap(scores[i]);
  }

  @override
  Widget build(BuildContext context) {
    final scores = widget.scores;
    final still = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(builder: (context, c) {
      final step = math.min(c.maxWidth / scores.length, 44.0);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) {
          _last = -1;
          _scrub(d.localPosition.dx, step);
        },
        onHorizontalDragUpdate: (d) => _scrub(d.localPosition.dx, step),
        child: SizedBox(
          height: 150,
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (i, s) in scores.indexed) SizedBox(width: step, child: _bar(i, s, step, still)),
          ]),
        ),
      );
    });
  }

  Widget _bar(int i, StartTimeScore s, double step, bool still) {
    final best = widget.best;
    final isSel = s.start.hour == widget.selected.hour && s.start.day == widget.selected.day;
    final isBest = s.start.day == best.start.day && s.start.hour == best.start.hour;
    // Staat de zon op het beste moment (op 5 minuten nauwkeurig), dan hoort hier hetzelfde cijfer als boven.
    final (frac, top) = hourValue(widget.selected == best.start && isBest ? best : s, widget.metric);
    final good = widget.metric != HourMetric.score || s.score >= 70;
    final label = isSel || s.start.hour % 3 == 0;
    // Voor TalkBack: elk staafje als knop met tijd en score, in plaats van alleen het uur.
    return Semantics(
      button: true,
      selected: isSel,
      excludeSemantics: true,
      label: '${dayLabel(s.start)} ${Fmt.time(s.start)}, score ${s.score}, ${s.verdict.toLowerCase()}${isBest ? ', beste moment' : ''}',
      onTap: () => widget.onTap(s),
      child: Column(children: [
        SizedBox(
          height: 20,
          child: isSel ? OverflowBox(maxWidth: 60, child: Text(top, maxLines: 1, style: TextStyle(fontSize: 13, fontFeatures: rwTnum, fontWeight: FontWeight.w600, color: RwColors.text))) : null,
        ),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            // Staafjes groeien bij openen één voor één omhoog.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? frac : 0, end: frac),
              duration: Duration(milliseconds: still ? 0 : 320 + 18 * i.clamp(0, 18)),
              curve: Curves.easeOutCubic,
              builder: (_, h, _) => FractionallySizedBox(
                heightFactor: h,
                child: AnimatedContainer(
                  duration: still ? Duration.zero : RwMotion.fast,
                  margin: EdgeInsets.symmetric(horizontal: step * 0.14),
                  decoration: BoxDecoration(
                    // Drie standen: gekozen = vol, goed uur = getint, de rest = grijs.
                    color: isSel ? RwColors.accent : (good ? RwColors.accent.withValues(alpha: 0.38) : RwColors.bar),
                    borderRadius: BorderRadius.circular(RwRadius.s),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 16,
          child: label
              ? OverflowBox(
                  maxWidth: 40,
                  child: Text('${s.start.hour}',
                      maxLines: 1, style: TextStyle(fontSize: 13, color: isSel ? RwColors.text : RwColors.subtle, fontWeight: isSel ? FontWeight.w700 : FontWeight.w500)))
              : null,
        ),
      ]),
    );
  }
}
