import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/run_helpers.dart';
import '../../domain/start_time_scoring.dart';
import '../../domain/verdict.dart';
import '../../shared/art/sun_arc.dart';
import '../planner/week_planner_screen.dart';
import '../record/record_run_screen.dart';
import 'confidence_chip.dart';
import 'live_countdown.dart';
import 'today_scene.dart';
import 'why_sheet.dart';

/// Onder de lucht: waarom dit moment, hoe zeker het is en wat je verder moet weten. Kort; de rest klapt uit.
class MomentDetails extends StatelessWidget {
  const MomentDetails({
    super.key,
    required this.verdict,
    required this.shown,
    required this.isBest,
    required this.durationMinutes,
    required this.lat,
    required this.lon,
  });
  final int durationMinutes;
  final double lat, lon;
  final RunVerdict verdict;
  final StartTimeScore shown;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    final v = verdict;
    final goNow = isBest && v.kind == VerdictKind.goNow;
    final s = goNow ? v.now : shown;
    final start = goNow ? DateTime.now() : s.start;
    final back = start.add(Duration(minutes: durationMinutes));
    final dark = darkWarning(start, Duration(minutes: durationMinutes), lat, lon);
    final gain = v.best.score - v.now.score;
    final shownText = isBest ? v.detail.toLowerCase() : '';
    final extra = [
      for (final r in s.reasons)
        // Wind en regenkans staan al groot in de lucht; hier alleen wat nieuw is.
        if (!r.startsWith('Prima') && !r.startsWith('Wind (') && !r.startsWith('Kans op regen') && !shownText.contains(r.toLowerCase())) r,
    ];
    final body = TextStyle(color: RwColors.muted, fontSize: 15, height: 1.45);
    Widget row(IconData icon, String text, {Color? color}) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, size: 18, color: color ?? RwColors.subtle)),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: body.copyWith(color: color))),
          ]),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (isBest) Text(v.detail, style: TextStyle(color: RwColors.text, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35)),
      if (!goNow && LiveCountdown.applies(s.start)) Padding(padding: const EdgeInsets.only(top: 8), child: LiveCountdown(at: s.start)),
      Align(
        alignment: Alignment.centerLeft,
        child: ConfidenceChip(lat: lat, lon: lon, start: s.start, minutes: durationMinutes, weather: s.weather, isBest: isBest),
      ),
      if (dark != null) row(Icons.nights_stay_outlined, dark, color: RwColors.warning),
      for (final r in extra.take(2)) row(Icons.info_outline, r),
      if (isBest && v.kind != VerdictKind.goNow && gain > 0 && whyNotNow(v) != null) row(Icons.schedule, '${whyNotNow(v)}.'),
      const SizedBox(height: 6),
      MoreDetails(
        child: Column(children: [
          row(Icons.home_outlined, '${goNow ? 'Ga je nu' : 'Ga je om ${Fmt.time(start)}'}, dan ben je rond ${Fmt.time(back)} terug ($durationMinutes min).'),
          const SizedBox(height: 12),
          SunArc(start: s.start, minutes: durationMinutes, lat: lat, lon: lon),
        ]),
      ),
      Wrap(spacing: 4, children: [
        if (isBest && v.best.reasons.isNotEmpty)
          TextButton(
            style: TextButton.styleFrom(padding: const EdgeInsets.only(right: 12)),
            onPressed: () => showWhySheet(context, v),
            child: Text(tr('Waarom dit moment?')),
          ),
        if (v.kind == VerdictKind.tough)
          TextButton(onPressed: () => openWeekPlanner(context), child: Text(tr('Betere dag')))
        else if (isBest && v.kind != VerdictKind.goNow)
          TextButton(onPressed: () => openRecorder(context), child: Text(tr('Toch nu'))),
      ]),
    ]);
  }
}
