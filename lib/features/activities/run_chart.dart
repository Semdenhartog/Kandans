import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/run_streams.dart';
import '../../shared/reveal.dart';

/// Tempo (goud, sneller = hoger), hoogte (vlak) en hartslag (rood) over de afstand.
/// Tik of sleep over de grafiek: een lijn schuift mee en bovenaan staan de waarden op dat punt.
class RunChart extends StatefulWidget {
  const RunChart({super.key, required this.streams, this.onScrub});
  final RunStreams streams;

  /// Afstand in meters onder de vinger (of null bij loslaten), bijv. om een stip op de kaart te zetten.
  final ValueChanged<double?>? onScrub;

  @override
  State<RunChart> createState() => _RunChartState();
}

class _RunChartState extends State<RunChart> {
  double? _meters;
  int _lastKm10 = -1;

  void _pick(Offset p, double width) {
    final total = widget.streams.totalDistance;
    if (total <= 0 || width <= 0) return;
    final m = (p.dx / width).clamp(0.0, 1.0) * total;
    // Tikje per 100 m, zodat je voelt dat je door de run schuift.
    final step = (m / 100).floor();
    if (step != _lastKm10) {
      _lastKm10 = step;
      HapticFeedback.selectionClick();
    }
    setState(() => _meters = m);
    widget.onScrub?.call(m);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.streams;
    final pace = paceSeries(s);
    final km = (s.totalDistance / 1000).toStringAsFixed(1).replaceAll('.', ',');
    final at = _meters == null ? null : runPointAt(s, pace, _meters!);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(height: 40, child: at == null ? _hint() : _readout(at)),
      SizedBox(
        height: 150,
        child: Semantics(
          label: 'Grafiek van tempo${s.altitude != null ? ', hoogte' : ''}${s.heartRate != null ? ' en hartslag' : ''} over $km kilometer.',
          excludeSemantics: true,
          child: LayoutBuilder(
            builder: (context, c) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _pick(d.localPosition, c.maxWidth),
              onHorizontalDragStart: (d) => _pick(d.localPosition, c.maxWidth),
              onHorizontalDragUpdate: (d) => _pick(d.localPosition, c.maxWidth),
              child: RevealIn(
                child: CustomPaint(painter: RunChartPainter(s, pace, cursor: _meters), size: Size.infinite),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _hint() => Align(
        alignment: Alignment.centerLeft,
        child: Text(tr('Tik of sleep over de grafiek'), style: TextStyle(color: RwColors.subtle, fontSize: 12)),
      );

  Widget _readout(RunPoint p) {
    Widget cell(String value, String label, Color color) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                maxLines: 1,
                style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w700, fontSize: 17, color: color, height: 1.1)),
            Text(label, style: TextStyle(color: RwColors.subtle, fontSize: 11)),
          ]),
        );
    return Row(children: [
      cell((p.meters / 1000).toStringAsFixed(2).replaceAll('.', ','), 'km', RwColors.text),
      cell(p.pace == null ? '–' : Fmt.pace(p.pace!).replaceAll(' /km', ''), tr('tempo /km'), RwColors.accent),
      if (widget.streams.heartRate != null) cell(p.heartRate == null ? '–' : '${p.heartRate!.round()}', tr('hartslag'), RwColors.danger),
      if (widget.streams.altitude != null) cell(p.altitude == null ? '–' : '${p.altitude!.round()} m', tr('hoogte'), RwColors.text),
    ]);
  }
}

/// Waarden op één punt van de run.
typedef RunPoint = ({double meters, double? pace, double? heartRate, double? altitude});

/// Tempo, hartslag en hoogte bij [meters] (dichtstbijzijnde meetpunt).
RunPoint runPointAt(RunStreams s, List<({double meters, double pace})> pace, double meters) {
  int nearest(List<double> xs) {
    var lo = 0, hi = xs.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) ~/ 2;
      xs[mid] < meters ? lo = mid + 1 : hi = mid;
    }
    return lo;
  }

  final i = s.length == 0 ? -1 : nearest(s.distance);
  final hr = i < 0 || s.heartRate == null ? null : s.heartRate![i];
  final pi = pace.isEmpty ? -1 : nearest([for (final p in pace) p.meters]);
  return (
    meters: meters,
    pace: pi < 0 ? null : pace[pi].pace,
    heartRate: hr != null && hr > 30 ? hr : null,
    altitude: i < 0 || s.altitude == null ? null : s.altitude![i],
  );
}

class RunChartPainter extends CustomPainter {
  RunChartPainter(this.s, this.pace, {this.cursor});
  final RunStreams s;
  final List<({double meters, double pace})> pace;
  final double? cursor;

  @override
  void paint(Canvas canvas, Size size) {
    final total = s.totalDistance;
    if (total <= 0) return;
    const bottomAxis = 14.0;
    final h = size.height - bottomAxis;
    double x(double m) => m / total * size.width;

    // Dunne hulplijnen, zodat het een echte grafiek is en geen los lijntje.
    final grid = Paint()
      ..color = RwColors.hairline
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      canvas.drawLine(Offset(0, h * i / 4), Offset(size.width, h * i / 4), grid);
    }

    final alt = s.altitude;
    if (alt != null) {
      final r = rangeOf(alt);
      final span = (r.max - r.min).clamp(15, double.infinity);
      final path = Path()..moveTo(0, h);
      for (var i = 0; i < s.length; i++) {
        path.lineTo(x(s.distance[i]), h - (alt[i] - r.min) / span * h * 0.45);
      }
      path
        ..lineTo(size.width, h)
        ..close();
      canvas.drawPath(path, Paint()..color = RwColors.bar);
    }

    final hr = s.heartRate;
    if (hr != null) {
      final valid = hr.where((v) => v > 30);
      if (valid.isNotEmpty) {
        final r = rangeOf(valid);
        final span = (r.max - r.min).clamp(10, double.infinity);
        final path = Path();
        var started = false;
        for (var i = 0; i < s.length; i++) {
          if (hr[i] <= 30) continue;
          final p = Offset(x(s.distance[i]), h - 6 - (hr[i] - r.min) / span * (h - 12));
          started ? path.lineTo(p.dx, p.dy) : path.moveTo(p.dx, p.dy);
          started = true;
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = RwColors.danger.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }

    if (pace.length >= 2) {
      final r = rangeOf(pace.map((p) => p.pace));
      final span = (r.max - r.min).clamp(20, double.infinity);
      final path = Path();
      for (var i = 0; i < pace.length; i++) {
        final p = Offset(x(pace[i].meters), 6 + (pace[i].pace - r.min) / span * (h - 12));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = RwColors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final kmStep = total <= 8000 ? 1000.0 : total <= 21000 ? 5000.0 : 10000.0;
    for (var m = kmStep; m < total; m += kmStep) {
      final tp = TextPainter(
        text: TextSpan(text: '${(m / 1000).round()}', style: TextStyle(fontFamily: RwFonts.body, color: RwColors.subtle, fontSize: 10)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x(m) - tp.width / 2, h + 2));
    }

    final c = cursor;
    if (c != null) {
      final cx = x(c.clamp(0, total));
      canvas.drawLine(Offset(cx, 0), Offset(cx, h), Paint()
        ..color = RwColors.text
        ..strokeWidth = 1.5);
      canvas.drawCircle(Offset(cx, 0), 3.5, Paint()..color = RwColors.text);
    }
  }

  @override
  bool shouldRepaint(covariant RunChartPainter old) => old.s != s || old.cursor != cursor;
}
