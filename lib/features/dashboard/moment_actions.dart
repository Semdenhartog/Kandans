import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/start_time_scoring.dart';
import '../../shared/alarm.dart';
import '../../shared/art/day_arc.dart';
import '../../shared/calendar.dart';
import '../../shared/widgets.dart';
import '../profile/share_app_screen.dart';
import '../record/record_run_screen.dart';
import 'hour_bars.dart' show dayLabel;

/// Eén hoofdactie, en twee stille knoppen ernaast.
class MomentActions extends StatelessWidget {
  const MomentActions({super.key, required this.s, required this.goNow, required this.isBest, required this.durationMinutes, required this.onSelect});
  final StartTimeScore s;
  final bool goNow, isBest;
  final int durationMinutes;
  final ValueChanged<StartTimeScore?> onSelect;

  @override
  Widget build(BuildContext context) {
    final w = s.weather;
    final remindAt = s.start.subtract(const Duration(minutes: 15));
    final alarm = !goNow && remindAt.isAfter(DateTime.now());
    final day = dayLabel(s.start), time = Fmt.time(s.start);
    Widget round(IconData icon, String tip, VoidCallback onTap) => IconButton(
          tooltip: tip,
          style: IconButton.styleFrom(fixedSize: const Size(56, 56), foregroundColor: Colors.white, backgroundColor: Colors.white.withValues(alpha: 0.14)),
          onPressed: onTap,
          icon: Icon(icon, size: 22),
        );
    return Column(children: [
      Row(children: [
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: arcInk,
              minimumSize: const Size.fromHeight(56),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(fontFamily: RwFonts.body, fontSize: 16, fontWeight: FontWeight.w700),
            ),
            onPressed: () async {
              HapticFeedback.lightImpact();
              if (!alarm) return openRecorder(context);
              final ok = await setAlarm(remindAt, 'Kadans: om $time lopen');
              if (!ok && context.mounted) showMessage(context, 'Kon geen wekker zetten. Zet hem zelf op ${Fmt.time(remindAt)}.', error: true);
            },
            icon: Icon(alarm ? Icons.alarm : Icons.play_arrow_rounded, size: 22),
            label: FittedBox(fit: BoxFit.scaleDown, child: Text(alarm ? 'Wekker ${Fmt.time(remindAt)}' : tr('Start run'), maxLines: 1)),
          ),
        ),
        if (!goNow) ...[
          const SizedBox(width: 10),
          round(Icons.event_available_outlined, tr('In je agenda zetten'), () => addToCalendar(
                context,
                title: tr('Hardlopen (Kadans)'),
                start: s.start,
                minutes: durationMinutes,
                details: 'Beste moment volgens Kadans: score ${s.score}. ${Fmt.temp(w.feelsLike ?? w.temperature)} gevoel, wind ${Fmt.wind(w.windSpeed)}.',
              )),
        ],
        const SizedBox(width: 10),
        round(Icons.ios_share, tr('Deel dit moment'), () => openShareApp(
              context,
              name: '',
              note: trf('Zin om mee te lopen? {dag} om {tijd} is het beste moment.', {'dag': day, 'tijd': time}),
              moment: ShareMoment(day: day, time: time, temp: Fmt.temp(w.feelsLike ?? w.temperature), wind: Fmt.wind(w.windSpeed), score: s.score),
            )),
      ]),
      if (!isBest)
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
          onPressed: () => onSelect(null),
          child: Text(tr('Terug naar het beste moment')),
        ),
    ]);
  }
}

/// Zorgt dat de klok en batterij leesbaar blijven: wit op de lucht, donker (met een effen strook) als je verder scrolt.
class HeroStatusBar extends StatefulWidget {
  const HeroStatusBar({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<HeroStatusBar> createState() => _HeroStatusBarState();
}

class _HeroStatusBarState extends State<HeroStatusBar> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;
    final light = !_past || RwColors.isDark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: RwColors.background,
        systemNavigationBarIconBrightness: RwColors.isDark ? Brightness.light : Brightness.dark,
      ),
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.axis != Axis.vertical || n.depth > 1) return false;
          final past = n.metrics.pixels > 480;
          if (past != _past) setState(() => _past = past);
          return false;
        },
        child: Stack(children: [
          widget.child,
          if (_past) Positioned(top: 0, left: 0, right: 0, height: MediaQuery.paddingOf(context).top, child: ColoredBox(color: RwColors.background)),
        ]),
      ),
    );
  }
}
