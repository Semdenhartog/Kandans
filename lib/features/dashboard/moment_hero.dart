import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/start_time_scoring.dart';
import '../../domain/verdict.dart';
import '../../shared/art/day_arc.dart';
import '../../shared/nav_buttons.dart';
import 'hour_bars.dart' show dayLabel;
import 'moment_actions.dart';
export 'moment_actions.dart' show HeroStatusBar;
import 'today_scene.dart' show isGoldenHour;
import 'weather_ambience.dart';

/// Het hart van Vandaag: één antwoord over de volle breedte. De lucht heeft de kleur van het gekozen moment, de boog is
/// je dag en de zon staat op je beste tijd. Sleep over de boog om te vergelijken.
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
    final w = s.weather;
    final sky = skyColors(skyFor(code: w.weatherCode, isDay: w.isDay, golden: isGoldenHour(s.start, lat, lon)));
    return Semantics(
      container: true,
      label: '${verdict.title}. $line',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: sky),
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(RwRadius.l)),
        ),
        child: Stack(children: [
          Positioned.fill(child: WeatherAmbience(weather: w)),
          Padding(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 6, 20, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Text(nowText, maxLines: 2, overflow: TextOverflow.ellipsis, style: _t(13.5, alpha: 0.78)),
                ),
                IconButton(tooltip: tr('Voorlezen'), icon: const Icon(Icons.volume_up_outlined, color: Colors.white), onPressed: onSpeak),
                const MeButton(color: Colors.white),
              ]),
              const SizedBox(height: 10),
              _DayTabs(all: all, shown: s, onSelect: onSelect),
              const SizedBox(height: 4),
              _Dial(score: s, goNow: goNow, all: all, onSelect: onSelect),
              const SizedBox(height: 14),
              Text(
                isBest ? line : trf('Je bekijkt een ander uur. Het beste moment is {tijd}.', {'tijd': '${dayLabel(verdict.best.start).toLowerCase()} ${Fmt.time(verdict.best.start)}'}),
                textAlign: TextAlign.center,
                style: _t(16, weight: FontWeight.w500, alpha: 0.95).copyWith(height: 1.4),
              ),
              const SizedBox(height: 20),
              Row(children: [
                _fact(tr('Gevoel'), Fmt.temp(w.feelsLike ?? w.temperature)),
                _fact(tr('Regen'), Fmt.pct(w.precipitationProbability)),
                _fact(tr('Wind'), w.windDirection == null ? Fmt.wind(w.windSpeed) : '${w.windSpeed.round()} ${Fmt.compass(w.windDirection!)}'),
              ]),
              const SizedBox(height: 22),
              MomentActions(s: s, goNow: goNow, isBest: isBest, durationMinutes: durationMinutes, onSelect: onSelect),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _fact(String label, String value) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, maxLines: 1, style: _t(24, weight: FontWeight.w700).copyWith(fontFamily: RwFonts.display, fontFeatures: rwTnum, height: 1.1)),
          ),
          const SizedBox(height: 3),
          Text(label, style: _t(13, alpha: 0.72)),
        ]),
      );
}

TextStyle _t(double size, {FontWeight weight = FontWeight.w500, double alpha = 1}) =>
    TextStyle(fontFamily: RwFonts.body, fontSize: size, fontWeight: weight, color: Colors.white.withValues(alpha: alpha));

/// Vandaag / Morgen: springt naar het beste uur van die dag.
class _DayTabs extends StatelessWidget {
  const _DayTabs({required this.all, required this.shown, required this.onSelect});
  final List<StartTimeScore> all;
  final StartTimeScore shown;
  final ValueChanged<StartTimeScore?> onSelect;

  @override
  Widget build(BuildContext context) {
    final days = <int, StartTimeScore>{};
    for (final s in all) {
      final b = days[s.start.day];
      if (b == null || s.score > b.score) days[s.start.day] = s;
    }
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (final best in days.values.take(2))
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size(48, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          onPressed: () {
            HapticFeedback.selectionClick();
            onSelect(best.start.day == shown.start.day ? null : best);
          },
          child: Text(
            tr(dayLabel(best.start)),
            style: _t(16, weight: best.start.day == shown.start.day ? FontWeight.w700 : FontWeight.w500, alpha: best.start.day == shown.start.day ? 1 : 0.6),
          ),
        ),
    ]);
  }
}

/// De boog met de grote tijd eronder.
class _Dial extends StatefulWidget {
  const _Dial({required this.score, required this.goNow, required this.all, required this.onSelect});
  final StartTimeScore score;
  final bool goNow;
  final List<StartTimeScore> all;
  final ValueChanged<StartTimeScore?> onSelect;

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> {
  DateTime? _last;

  void _pick(Offset p, Size size) {
    final h = arcHourAt(p, size);
    if (h == null) return;
    StartTimeScore? near;
    for (final s in widget.all) {
      if (s.start.day != widget.score.start.day) continue;
      if (near == null || (s.start.hour + 0.5 - h).abs() < (near.start.hour + 0.5 - h).abs()) near = s;
    }
    if (near == null || near.start == _last) return;
    _last = near.start;
    HapticFeedback.selectionClick();
    widget.onSelect(near);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.score;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final today = DateTime.now();
    final hours = {for (final x in widget.all) if (x.start.day == s.start.day) x.start.hour: x.score};
    return LayoutBuilder(builder: (context, c) {
      final size = Size(c.maxWidth, math.min(c.maxWidth / 2 + 24, 218));
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _pick(d.localPosition, size),
        onHorizontalDragStart: (_) => _last = null,
        onHorizontalDragUpdate: (d) => _pick(d.localPosition, size),
        child: SizedBox.fromSize(
          size: size,
          child: Stack(alignment: Alignment.bottomCenter, children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              curve: Curves.easeOutCubic,
              builder: (_, p, _) => TweenAnimationBuilder<double>(
                tween: Tween(end: arcT(s.start)),
                duration: still ? Duration.zero : const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                builder: (_, m, _) => CustomPaint(
                  size: size,
                  painter: DayArcPainter(
                    scores: hours,
                    marker: m,
                    now: s.start.day == today.day ? arcT(today) : null,
                    progress: p,
                    labelStyle: _t(12, weight: FontWeight.w600, alpha: 0.72),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 52),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    widget.goNow ? tr('Nu') : Fmt.time(s.start),
                    textScaler: TextScaler.noScaling, // is al zo groot als past; groter raakt de boog
                    style: _t(88, weight: FontWeight.w800).copyWith(fontFamily: RwFonts.display, fontFeatures: rwTnum, height: 1, letterSpacing: -2),
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '${s.score}', style: _t(18, weight: FontWeight.w800).copyWith(fontFamily: RwFonts.display, fontFeatures: rwTnum, color: arcGold)),
                    TextSpan(text: '  ${tr(s.verdict)}', style: _t(16, weight: FontWeight.w700).copyWith(color: arcGold)),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      );
    });
  }
}
