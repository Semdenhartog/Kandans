import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../shared/film.dart';
import '../../domain/run_helpers.dart' show sunTimes;
import '../../data/models/models.dart';
import '../../shared/art/tilt.dart';
import '../../shared/widgets.dart';
import '../../shared/nav_buttons.dart';

/// Binnen een uur van zonsopkomst of -ondergang (gouden uur).
bool isGoldenHour(DateTime t, double lat, double lon) {
  final st = sunTimes(t, lat, lon);
  bool near(DateTime? x) => x != null && t.difference(x).inMinutes.abs() <= 60;
  return near(st.sunrise) || near(st.sunset);
}


/// Mist, buien of grijs: dan past de mistfoto beter dan de zonnige heide.
bool isFoggy(HourWeather? w) {
  if (w == null) return false;
  final c = w.weatherCode ?? 0;
  return c == 3 || c == 45 || c == 48 || (c >= 51 && c <= 67) || (c >= 80 && c <= 82) || (w.precipitationProbability ?? 0) >= 50;
}

/// Kop van Vandaag als er vandaag geen loopmoment meer is.
class TodayScene extends StatelessWidget {
  const TodayScene({super.key, required this.greeting, required this.subLine, this.weather});
  final String greeting, subLine;
  final HourWeather? weather;

  @override
  Widget build(BuildContext context) => FilmHero(
        film: Film.forWeather(weather),
        height: 300,
        size: 44,
        title: greeting,
        sub: subLine,
        top: const Row(mainAxisAlignment: MainAxisAlignment.end, children: [MeButton()]),
      );
}

/// De advieskaart kantelt een fractie mee met de telefoon (3D-gevoel). Uit bij "minder beweging":
/// dan staat de bewegingssensor niet aan.
class TiltCard extends StatelessWidget {
  const TiltCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    final inner = RepaintBoundary(child: child);
    return AnimatedBuilder(
      animation: Tilt.instance,
      child: inner,
      builder: (_, c) {
        final t = Tilt.instance.value;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0009)
            ..rotateX(-t.dy * 0.045)
            ..rotateY(t.dx * 0.06),
          child: c,
        );
      },
    );
  }
}

/// Grote tijd die bij verschijnen naar het beste moment toe telt (null = "Nu").
class CountClock extends StatelessWidget {
  const CountClock({required this.time, required this.style});
  final DateTime? time;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final t = time;
    if (t == null) return Text(tr('Nu'), style: style);
    final target = (t.hour * 60 + t.minute).toDouble();
    return CountUpText(
      key: ValueKey(t),
      value: target,
      from: math.max(0, target - 75),
      style: style,
      format: (v) {
        final m = v.round();
        return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
      },
    );
  }
}

/// Drie feiten op een rij tussen dunne lijntjes: label in typemachine-letters, waarde groot.
class FactRow extends StatelessWidget {
  const FactRow({required this.facts});
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border.symmetric(horizontal: BorderSide(color: RwColors.hairline)),
        ),
        child: Row(children: [
          for (final (label, value) in facts)
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: SectionLabel.style(color: RwColors.subtle).copyWith(fontSize: 13)),
                SizedBox(height: 3),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: 19, fontWeight: FontWeight.w500, color: RwColors.text, letterSpacing: -0.8)),
              ]),
            ),
        ]),
      );
}

/// "Meer over dit moment": de zonneboog staat ingeklapt, zodat de kaart rustig blijft.
class MoreDetails extends StatefulWidget {
  const MoreDetails({required this.child});
  final Widget child;

  @override
  State<MoreDetails> createState() => MoreDetailsState();
}

class MoreDetailsState extends State<MoreDetails> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact, foregroundColor: RwColors.muted, padding: EdgeInsets.zero),
            onPressed: () => setState(() => _open = !_open),
            icon: Icon(_open ? Icons.expand_less : Icons.expand_more, size: 18),
            label: Text(_open ? tr('Minder') : tr('Meer over dit moment')),
          ),
        ),
        AnimatedSize(
          duration: Duration(milliseconds: 220),
          curve: Curves.easeOut,
          child: _open ? widget.child : SizedBox(width: double.infinity),
        ),
      ]);
}

/// "§ 02 Deze week": je trainingen van de komende dagen als veegrij, met een randje van de volgende kaart.
/// Binnen de weersverwachting (36 uur) staat het beste moment erbij. Zonder schema: één knop naar Deze week.
