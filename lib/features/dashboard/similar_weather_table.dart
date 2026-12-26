import 'package:flutter/material.dart';
import '../../shared/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../domain/similar_weather.dart';

/// "Zo liep je bij dit weer": je laatste runs bij ongeveer hetzelfde weer, met tempo en hoe het voelde.
/// Pas zichtbaar bij minstens 2 van zulke runs (anders is het een lege, nepperige tabel).
class SimilarWeatherTable extends ConsumerWidget {
  const SimilarWeatherTable({super.key, required this.weather});
  final HourWeather weather;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final runs = similarWeatherRuns(all, weather);
    final expect = expectedPace(runs);
    if (expect == null) return const SizedBox.shrink();
    final head = TextStyle(color: RwColors.subtle, fontSize: 13, fontWeight: FontWeight.w700);
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(calmCase(tr('ZO LIEP JE BIJ DIT WEER')), style: head.copyWith(fontSize: 15, color: RwColors.text))),
          Text(trf('verwacht {tempo}', {'tempo': Fmt.pace(expect)}),
              style: TextStyle(color: RwColors.good, fontWeight: FontWeight.w700, fontSize: 13, fontFeatures: rwTnum)),
        ]),
        const SizedBox(height: 6),
        Table(
          columnWidths: const {0: FlexColumnWidth(1.1), 1: FlexColumnWidth(1.5), 2: FlexColumnWidth(1), 3: IntrinsicColumnWidth()},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(children: [
              Text(tr('Datum'), style: head),
              Text(tr('Weer'), style: head),
              Text(tr('Tempo'), style: head, textAlign: TextAlign.right),
              const SizedBox(width: 64),
            ]),
            for (final r in runs) _row(r),
          ],
        ),
      ]),
    );
  }

  TableRow _row(SimilarRun r) {
    final a = r.activity;
    final (label, bg, fg) = switch (a.feel) {
      3 => (tr('top'), RwColors.good, RwColors.surface),
      2 => (tr('oké'), RwColors.surfaceHigh, RwColors.text),
      1 => (tr('zwaar'), RwColors.surfaceHigh, RwColors.danger),
      _ => ('', Colors.transparent, RwColors.text),
    };
    final cell = TextStyle(fontFeatures: rwTnum, fontSize: 15);
    return TableRow(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: RwColors.hairline))),
      children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(Fmt.date(a.startedAt), style: cell, maxLines: 1)),
        Text(
          [Fmt.temp(a.feelsLikeCelsius ?? a.temperatureCelsius), if (a.windSpeedKmh != null) Fmt.wind(a.windSpeedKmh)].join(' · '),
          style: cell.copyWith(color: RwColors.muted),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(Fmt.pace(r.paceSecPerKm).replaceAll(' /km', ''), style: cell.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.right),
        Align(
          alignment: Alignment.centerRight,
          child: label.isEmpty
              ? const SizedBox(width: 64)
              : Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(RwRadius.s)),
                  child: Text(label, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
        ),
      ],
    );
  }
}
