import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../domain/log_kpis.dart';
import '../../shared/widgets.dart';

/// Vier cijfervakken bovenaan het Logboek: afstand, tijd, tempo en hartslag over de laatste 30 dagen,
/// met het verschil met de 30 dagen daarvoor en een lijntje van 8 weken dat zich bij openen tekent.
class LogKpiGrid extends StatelessWidget {
  const LogKpiGrid({super.key, required this.activities});
  final List<Activity> activities;

  @override
  Widget build(BuildContext context) {
    final k = logKpis(activities, DateTime.now());
    if (k == null) return const SizedBox.shrink();
    String km(double v) => '${v.toStringAsFixed(v >= 100 ? 0 : 1).replaceAll('.', ',')} km';
    final tiles = [
      _Tile(label: tr('AFSTAND'), kpi: k.km, format: km, higherIsBetter: true),
      _Tile(label: tr('TIJD'), kpi: k.seconds, format: Fmt.duration, higherIsBetter: true),
      _Tile(label: tr('GEM. TEMPO'), kpi: k.pace, format: (v) => Fmt.pace(v).replaceAll(' /km', ''), higherIsBetter: false, unit: '/km'),
      _Tile(label: tr('HARTSLAG'), kpi: k.heartRate, format: (v) => '${v.round()}', unit: 'bpm'),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: SectionLabel(trf('Laatste 30 dagen · {n} runs', {'n': k.runs})),
        ),
        Row(children: [Expanded(child: tiles[0]), const SizedBox(width: 10), Expanded(child: tiles[1])]),
        const SizedBox(height: 10),
        Row(children: [Expanded(child: tiles[2]), const SizedBox(width: 10), Expanded(child: tiles[3])]),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.kpi, required this.format, this.higherIsBetter, this.unit});
  final String label;
  final LogKpi kpi;
  final String Function(double) format;

  /// true/false = groen bij beter; null = neutraal (hartslag: hoger of lager is niet vanzelf beter).
  final bool? higherIsBetter;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final v = kpi.value;
    final pct = kpi.changePct;
    final better = pct == null || higherIsBetter == null || pct.abs() < 1 ? null : (pct > 0) == higherIsBetter;
    final color = better == null ? RwColors.muted : (better ? RwColors.good : RwColors.warning);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: RwColors.surface,
        borderRadius: BorderRadius.circular(RwRadius.s),
        border: Border.all(color: RwColors.hairline),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(calmCase(label), style: TextStyle(color: RwColors.subtle, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: v == null
                  ? Text('–', style: _big)
                  : CountUpText(value: v, from: v * 0.6, format: format, style: _big),
            ),
          ),
          if (unit != null && v != null) Text(' $unit', style: TextStyle(color: RwColors.subtle, fontSize: 13)),
        ]),
        Text(
          pct == null ? tr('geen vergelijking') : '${pct >= 0 ? '+' : '−'}${pct.abs().round()}% ${tr('t.o.v. ervoor')}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        SizedBox(height: 26, width: double.infinity, child: _Spark(values: kpi.weeks)),
      ]),
    );
  }

  static TextStyle get _big => TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, fontSize: 24, height: 1.1, letterSpacing: -1.0);
}

/// Lijntje over 8 weken (lege weken worden overgeslagen), tekent zich in ruim een halve seconde.
class _Spark extends StatelessWidget {
  const _Spark({required this.values});
  final List<double?> values;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, t, _) => CustomPaint(painter: _SparkPainter(values, t, RwColors.accent)),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.t, this.color);
  final List<double?> values;
  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = <Offset>[];
    final known = [for (final v in values) if (v != null) v];
    if (known.length < 2) return;
    final lo = known.reduce((a, b) => a < b ? a : b), hi = known.reduce((a, b) => a > b ? a : b);
    final span = hi - lo == 0 ? 1.0 : hi - lo;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      pts.add(Offset(i / (values.length - 1) * size.width, size.height - 3 - (v - lo) / span * (size.height - 6)));
    }
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final metric = path.computeMetrics().fold<Path>(Path(), (out, m) => out..addPath(m.extractPath(0, m.length * t), Offset.zero));
    canvas.drawPath(metric, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round);
    if (t >= 1) canvas.drawCircle(pts.last, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) => old.t != t || old.values != values;
}
