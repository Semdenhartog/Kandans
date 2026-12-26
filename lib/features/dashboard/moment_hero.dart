import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/start_time_scoring.dart';
import '../../domain/verdict.dart';
import '../../shared/film.dart';
import '../../shared/nav_buttons.dart';
import 'hour_bars.dart' show dayLabel;
import 'moment_actions.dart';
import 'today_scene.dart' show isGoldenHour;
export 'moment_actions.dart' show HeroStatusBar;

/// Het hart van Vandaag: een foto van het weer op jouw moment, daaronder groot de tijd, één zin en je dag als lijn.
/// Sleep over de lijn om een ander uur te bekijken.
class MomentHero extends StatelessWidget {
  const MomentHero({
    super.key,
    required this.verdict,
    required this.shown,
    required this.isBest,
    required this.all,
    required this.line,
    required this.nowText,
    required this.durationMinutes,
    required this.lat,
    required this.lon,
    required this.onSelect,
    required this.onSpeak,
  });

  final RunVerdict verdict;
  final StartTimeScore shown;
  final bool isBest;
  final List<StartTimeScore> all;
  final String line, nowText;
  final int durationMinutes;
  final double lat, lon;

  /// Gekozen uur; null = terug naar het beste moment.
  final ValueChanged<StartTimeScore?> onSelect;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    final goNow = isBest && verdict.kind == VerdictKind.goNow;
    final s = goNow ? verdict.now : shown;
    final film = Film.forWeather(s.weather, golden: isGoldenHour(s.start, lat, lon));
    final mq = MediaQuery.of(context);
    final height = (mq.size.height - 96).clamp(620.0, 780.0);
    return Semantics(
      container: true,
      label: '${verdict.title}. $line',
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Stack(children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: height * 0.8,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: SizedBox.expand(
                key: ValueKey(film),
                child: Stack(fit: StackFit.expand, children: [FilmPhoto(film, focus: 0.36), const FilmScrim(from: 0.42)]),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, mq.padding.top + 4, 20, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height - mq.padding.top - 20),
              child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text(nowText, maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(16, weight: FontWeight.w500))),
                  IconButton(tooltip: tr('Voorlezen'), icon: const Icon(Icons.volume_up_outlined), onPressed: onSpeak),
                  const MeButton(),
                ]),
                Padding(
                  padding: EdgeInsets.only(top: height * 0.3),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _DayTabs(all: all, shown: s, isBest: isBest, goNow: goNow, onSelect: onSelect),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          goNow ? tr('Nu') : Fmt.time(s.start),
                          textScaler: TextScaler.noScaling, // is al zo groot als past
                          style: RwText.big(goNow ? 136 : 124),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isBest
                          ? line
                          : trf('Je bekijkt een ander uur. Het beste moment is {tijd}.',
                              {'tijd': '${dayLabel(verdict.best.start).toLowerCase()} ${Fmt.time(verdict.best.start)}'}),
                      style: _t(18).copyWith(height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    _DayLine(score: s, all: all, onSelect: onSelect),
                    const SizedBox(height: 14),
                    MomentActions(s: s, goNow: goNow, isBest: isBest, durationMinutes: durationMinutes, onSelect: onSelect),
                  ]),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

TextStyle _t(double size, {FontWeight weight = FontWeight.w400}) => TextStyle(fontSize: size, fontWeight: weight, color: RwColors.text);

/// "Je beste moment", met rechts de andere dag: springt naar het beste uur van die dag.
class _DayTabs extends StatelessWidget {
  const _DayTabs({required this.all, required this.shown, required this.isBest, required this.goNow, required this.onSelect});
  final List<StartTimeScore> all;
  final StartTimeScore shown;
  final bool isBest, goNow;
  final ValueChanged<StartTimeScore?> onSelect;

  @override
  Widget build(BuildContext context) {
    final days = <int, StartTimeScore>{};
    for (final s in all) {
      final b = days[s.start.day];
      if (b == null || s.score > b.score) days[s.start.day] = s;
    }
    final other = days.values.where((b) => b.start.day != shown.start.day).firstOrNull;
    final day = dayLabel(shown.start);
    return Row(children: [
      Expanded(
        child: Text(
          goNow
              ? tr('Dit is je moment')
              : !isBest
                  ? tr(day)
                  : day == 'Vandaag'
                      ? tr('Je beste moment')
                      : trf('Je beste moment, {dag}', {'dag': tr(day).toLowerCase()}),
          style: _t(17, weight: FontWeight.w500),
        ),
      ),
      if (other != null)
        TextButton(
          onPressed: () {
            HapticFeedback.selectionClick();
            onSelect(other);
          },
          child: Text(tr(dayLabel(other.start))),
        ),
    ]);
  }
}

/// Je dag als één lijn: hoe hoger, hoe beter het loopweer. De gele stip is het uur dat je bekijkt.
class _DayLine extends StatefulWidget {
  const _DayLine({required this.score, required this.all, required this.onSelect});
  final StartTimeScore score;
  final List<StartTimeScore> all;
  final ValueChanged<StartTimeScore?> onSelect;

  @override
  State<_DayLine> createState() => _DayLineState();
}

class _DayLineState extends State<_DayLine> {
  DateTime? _last;

  List<StartTimeScore> get _day => [
        for (final s in widget.all)
          if (s.start.day == widget.score.start.day) s,
      ]..sort((a, b) => a.start.compareTo(b.start));

  void _pick(double x, double width) {
    final day = _day;
    if (day.length < 2) return;
    final near = day[((x / width).clamp(0.0, 1.0) * (day.length - 1)).round()];
    if (near.start == _last) return;
    _last = near.start;
    HapticFeedback.selectionClick();
    widget.onSelect(near);
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    if (day.length < 2) return const SizedBox.shrink();
    final first = day.first.start, span = math.max(1, day.last.start.difference(first).inMinutes);
    final mark = (widget.score.start.difference(first).inMinutes / span).clamp(0.0, 1.0);
    final step = math.max(1, ((day.length - 1) / 4).ceil());
    return Semantics(
      label: tr('Loopweer per uur. Sleep om een ander uur te bekijken.'),
      child: LayoutBuilder(
        builder: (context, c) => GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _pick(d.localPosition.dx, c.maxWidth),
          onHorizontalDragStart: (_) => _last = null,
          onHorizontalDragUpdate: (d) => _pick(d.localPosition.dx, c.maxWidth),
          child: Column(children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: mark),
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              builder: (_, m, _) => CustomPaint(size: Size(c.maxWidth, 58), painter: DayLinePainter([for (final s in day) s.score.toDouble()], m)),
            ),
            const SizedBox(height: 4),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              for (var i = 0; i < day.length; i += step) Text('${day[i].start.hour}', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: 13, color: RwColors.muted)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Lijn met een stip op [mark] (0–1).
class DayLinePainter extends CustomPainter {
  DayLinePainter(this.values, this.mark);
  final List<double> values;
  final double mark;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min), hi = values.reduce(math.max), r = math.max(hi - lo, 8);
    const pad = 9.0;
    double x(double t) => pad + t * (size.width - 2 * pad);
    double y(double v) => size.height - pad - (v - lo) / r * (size.height - 2 * pad);
    double at(double t) {
      final f = t * (values.length - 1), i = f.floor().clamp(0, values.length - 2);
      return values[i] + (values[i + 1] - values[i]) * (f - i);
    }

    final path = Path()..moveTo(x(0), y(values.first));
    for (var i = 1; i < values.length; i++) {
      path.lineTo(x(i / (values.length - 1)), y(values[i]));
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = RwColors.text
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round);
    canvas.drawCircle(Offset(x(mark), y(at(mark))), 7, Paint()..color = RwColors.spark);
  }

  @override
  bool shouldRepaint(covariant DayLinePainter old) => old.mark != mark || old.values != values;
}
