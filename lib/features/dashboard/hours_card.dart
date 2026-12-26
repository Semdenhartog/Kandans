import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/start_time_scoring.dart';
import '../../shared/widgets.dart';
import 'hour_bars.dart';
import 'similar_weather_table.dart';

/// Kaart "Weercijfer per uur" op Vandaag: kies wat de staafjes tonen (score, temperatuur of regen),
/// zie de cijfers van het gekozen uur bovenaan en daaronder hoe je eerder liep bij dit weer.
class HoursCard extends StatefulWidget {
  const HoursCard({
    super.key,
    required this.bars,
    required this.best,
    required this.shown,
    required this.goodOnly,
    required this.onGoodOnly,
    required this.onSelect,
  });

  final List<StartTimeScore> bars;
  final StartTimeScore best, shown;
  final bool goodOnly;
  final ValueChanged<bool> onGoodOnly;
  final ValueChanged<StartTimeScore> onSelect;

  @override
  State<HoursCard> createState() => _HoursCardState();
}

class _HoursCardState extends State<HoursCard> {
  HourMetric _metric = HourMetric.score;

  @override
  Widget build(BuildContext context) {
    // Alleen de gekozen dag: zo past alles in beeld, zonder opzij te vegen.
    final bars = [for (final b in widget.bars) if (b.start.day == widget.shown.start.day) b];
    return RwCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(child: SectionLabel('Weercijfer per uur', number: 2)),
            Text(tr('Goede uren'), style: TextStyle(color: RwColors.muted, fontSize: 13)),
            Transform.scale(scale: 0.8, child: Switch(value: widget.goodOnly, onChanged: widget.onGoodOnly)),
          ]),
          const SizedBox(height: 8),
          SegmentedButton<HourMetric>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: [
              // FittedBox: 'Temperatuur' brak op smalle telefoons af als 'Temperatuu/r'.
              ButtonSegment(value: HourMetric.score, label: FittedBox(fit: BoxFit.scaleDown, child: Text(tr('Score'), maxLines: 1))),
              ButtonSegment(value: HourMetric.temp, label: FittedBox(fit: BoxFit.scaleDown, child: Text(tr('Temperatuur'), maxLines: 1))),
              ButtonSegment(value: HourMetric.rain, label: FittedBox(fit: BoxFit.scaleDown, child: Text(tr('Regen'), maxLines: 1))),
            ],
            selected: {_metric},
            onSelectionChanged: (v) => setState(() => _metric = v.first),
          ),
          const SizedBox(height: 14),
          _Readout(s: widget.shown),
          const SizedBox(height: 10),
          if (bars.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(tr('Geen uren met een goede score (70 of hoger) in de komende 36 uur.'), style: TextStyle(color: RwColors.muted)),
            )
          else
            HourBars(scores: bars, best: widget.best, selected: widget.shown.start, onTap: widget.onSelect, metric: _metric),
          if (bars.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                switch (_metric) {
                  HourMetric.score => tr('Hoger is beter · tik of sleep om te vergelijken'),
                  HourMetric.temp => tr('Gevoelstemperatuur per uur · tik op een uur'),
                  HourMetric.rain => tr('Kans op regen per uur · tik op een uur'),
                },
                style: TextStyle(color: RwColors.subtle, fontSize: 13),
              ),
            ),
          SimilarWeatherTable(weather: widget.shown.weather),
        ],
      ),
    );
  }
}

/// Vier cijfers van het gekozen uur; ze wisselen met een korte overgang als je een ander uur kiest.
class _Readout extends StatelessWidget {
  const _Readout({required this.s});
  final StartTimeScore s;

  @override
  Widget build(BuildContext context) {
    final w = s.weather;
    final still = MediaQuery.disableAnimationsOf(context);
    Widget cell(String value, String label) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AnimatedSwitcher(
              duration: still ? Duration.zero : const Duration(milliseconds: 220),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(a), child: child),
              ),
              child: FittedBox(
                  key: ValueKey(value),
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, maxLines: 1,
                      style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, fontSize: 20, height: 1.1, letterSpacing: -0.8))),
            ),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
          ]),
        );
    return Semantics(
      label: '${Fmt.time(s.start)}, ${Fmt.temp(w.feelsLike ?? w.temperature)}, regenkans ${Fmt.pct(w.precipitationProbability)}, wind ${Fmt.wind(w.windSpeed)}',
      excludeSemantics: true,
      child: Row(children: [
        cell(Fmt.time(s.start), dayLabel(s.start).toLowerCase()),
        cell(Fmt.temp(w.feelsLike ?? w.temperature), tr('gevoel')),
        cell(Fmt.pct(w.precipitationProbability), tr('regenkans')),
        cell(Fmt.wind(w.windSpeed), tr('wind')),
      ]),
    );
  }
}
