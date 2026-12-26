import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/heart_rate_service.dart';
import '../../data/services/sync_service.dart';
import '../../domain/race_forecast.dart';
import '../../domain/readiness.dart';
import '../../domain/training_load.dart';
import '../../domain/training_plan.dart';
import '../../domain/weekly_load.dart';
import '../../domain/weekly_report.dart';
import '../../shared/flip_digits.dart';
import '../../shared/widgets.dart';
import '../activities/fitness_screen.dart';
import '../activities/year_story_screen.dart';
import '../planner/training_plan_screen.dart';
import 'dashboard_providers.dart';
import '../../data/services/run_pause_store.dart';
import '../../data/services/health_consent.dart';
import 'package:runwise/core/error_reporter.dart';

/// "Jij vandaag": training uit je schema, je klaar-score, herstel en vorm.
class TodayCard extends ConsumerWidget {
  const TodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runs = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final plan = ref.watch(planProvider).value ?? const <PlanSession>[];
    final body = ref.watch(bodySignalsProvider).value;
    final weather = ref.watch(forecastProvider).value?.at(DateTime.now());
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final session = plan.where((s) => s.date == today).firstOrNull;
    final next = plan.where((s) => s.date.isAfter(today)).firstOrNull;
    final doneToday = session != null &&
        sessionDone(session, [for (final a in runs) (start: a.startedAt, meters: a.distanceMeters, seconds: a.movingTimeSeconds)]);

    final maxHr = HeartRateService.instance.maxHr.value;
    final threshold = estimateThresholdPace(runs);
    final recent = [
      for (final a in runs)
        if (now.difference(a.startedAt).inHours < 96)
          (end: a.startedAt.add(Duration(seconds: a.movingTimeSeconds)), load: runLoad(a, thresholdPace: threshold, maxHr: maxHr)),
    ];
    final recovery = recoveryHours(recent, now);
    final series = runs.isEmpty ? const <FitnessDay>[] : fitnessSeries(runs, now, days: 1, maxHr: maxHr);
    final form = series.isEmpty ? null : formAdvice(series.last);
    final ready = readiness(body: body ?? const BodySignals(), recoveryHours: recovery, form: series.isEmpty ? null : series.last.form);
    final hardToday = session != null &&
        !doneToday &&
        (session.kind == SessionKind.tempo || session.kind == SessionKind.interval || session.kind == SessionKind.long);

    if (plan.isEmpty && runs.isEmpty) return const SizedBox.shrink();
    return RwCard(
      title: 'JIJ VANDAAG',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (runs.isNotEmpty) ...[
            _ReadinessRow(ready: ready, hasBody: body != null && !body.isEmpty),
            const Divider(height: 22),
          ],
          if (session != null) ...[
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: sessionColor(session.kind).withValues(alpha: 0.18),
                  child: doneToday
                      ? Icon(Icons.check, color: RwColors.good)
                      : Icon(sessionIcon(session.kind), color: sessionColor(session.kind)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(doneToday ? 'Gedaan: ${session.title}' : session.title,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(session.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: RwColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
            if (hardToday && ready.suggestEasy && runs.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: RwColors.warning.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(RwRadius.m)),
                child: Text(
                  'Je klaar-score is ${ready.score}. Een stevige training kan vandaag beter een rustige worden.',
                  style: TextStyle(color: RwColors.warning),
                ),
              ),
            ],
            if (!doneToday && session.kind != SessionKind.race) ...[
              const SizedBox(height: 10),
              // Tonaal: oranje tint i.p.v. vol oranje, zodat er per scherm één hoofdknop is.
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: RwColors.accent.withValues(alpha: 0.16),
                  foregroundColor: RwColors.accentLight,
                  side: BorderSide(color: RwColors.accent.withValues(alpha: 0.35)),
                ),
                onPressed: () => showSessionBriefing(context, hardToday && ready.suggestEasy ? easierSession(session) : session,
                    readinessScore: runs.isEmpty ? null : ready.score),
                icon: const Icon(Icons.play_arrow),
                label: Text(hardToday && ready.suggestEasy ? 'Start de rustige versie' : 'Start je training'),
              ),
              if (session.kind != SessionKind.easy || !(hardToday && ready.suggestEasy))
                TextButton(
                  onPressed: () => hardToday && ready.suggestEasy
                      ? startSession(context, session, weather: weather)
                      : startSession(context, easierSession(session), weather: weather),
                  style: TextButton.styleFrom(foregroundColor: RwColors.muted),
                  child: Text(hardToday && ready.suggestEasy ? 'Toch de gewone training' : 'Niet helemaal fit? Maak het lichter'),
                ),
            ],
          ] else if (plan.isNotEmpty)
            Row(
              children: [
                Icon(Icons.hotel_outlined, color: RwColors.muted),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    next == null ? 'Je schema is klaar.' : 'Rustdag. Volgende: ${next.title} (${Fmt.date(next.date)}).',
                    style: TextStyle(color: RwColors.muted),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => openTrainingPlan(context),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Maak een gratis trainingsschema'),
              ),
            ),
          if (plan.isNotEmpty) const PlanCheckCard(compact: true),
          if (runs.isNotEmpty) ...[
            const Divider(height: 22),
            Row(
              children: [
                Expanded(
                  child: _Mini(
                    icon: Icons.battery_charging_full,
                    label: 'Herstel',
                    value: recovery < 1 ? 'Hersteld' : 'nog ${recovery.round()} u',
                    color: recovery < 1 ? RwColors.good : (recovery > 36 ? RwColors.warning : RwColors.muted),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => openFitness(context),
                    child: _Mini(icon: Icons.show_chart, label: 'Vorm', value: form?.title ?? '–', color: RwColors.accent),
                  ),
                ),
                if (plan.isNotEmpty)
                  Expanded(
                    child: InkWell(
                      onTap: () => openTrainingPlan(context),
                      child: _Mini(icon: Icons.calendar_month_outlined, label: 'Schema', value: 'Bekijk', color: RwColors.muted),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Color _scoreColor(int s) => s >= 75 ? RwColors.good : (s >= 50 ? RwColors.accent : (s >= 30 ? RwColors.warning : RwColors.danger));

class _ReadinessRow extends ConsumerWidget {
  const _ReadinessRow({required this.ready, required this.hasBody});
  final Readiness ready;
  final bool hasBody;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _scoreColor(ready.score);
    return InkWell(
      borderRadius: BorderRadius.circular(RwRadius.m),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => _ReadinessSheet(ready: ready, hasBody: hasBody),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            // Ring vult zich en het getal telt op.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ready.score.toDouble()),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: v / 100,
                      strokeWidth: 5,
                      strokeCap: StrokeCap.round,
                      color: color,
                      backgroundColor: RwColors.bar,
                    ),
                  ),
                  Text('${v.round()}', style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, color: color, fontSize: 17)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Klaar-score', style: TextStyle(color: RwColors.subtle, fontSize: 13)),
                Text(ready.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (!hasBody && Platform.isAndroid)
                  Text('Tik om slaap en HRV van je horloge mee te nemen', style: TextStyle(color: RwColors.subtle, fontSize: 13)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: RwColors.subtle),
        ],
      ),
    );
  }
}

class _ReadinessSheet extends ConsumerWidget {
  const _ReadinessSheet({required this.ready, required this.hasBody});
  final Readiness ready;
  final bool hasBody;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Klaar-score ${ready.score}', style: const TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.9)),
            Text(ready.title, style: TextStyle(color: _scoreColor(ready.score), fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            for (final f in ready.factors)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(f.effect >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 18, color: f.effect >= 0 ? RwColors.good : RwColors.warning),
                    const SizedBox(width: 8),
                    Expanded(child: Text('${f.label}: ${f.text}')),
                    Text(f.effect >= 0 ? '+${f.effect}' : '${f.effect}', style: TextStyle(color: RwColors.subtle)),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            Text(
              'De score begint bij 70 en gaat omhoog of omlaag door je slaap, rusthartslag en HRV (vergeleken met jouw normaal) '
              'en hoeveel herstel je nog nodig hebt. Het is een hulpmiddel: luister ook naar je lichaam.',
              style: TextStyle(color: RwColors.subtle, fontSize: 13, height: 1.4),
            ),
            if (!hasBody && Platform.isAndroid) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  if (!await HealthConsent.ensure(context)) return;
                  final ok = await ref.read(syncServiceProvider).connectBody();
                  ref.invalidate(bodySignalsProvider);
                  if (!context.mounted) return;
                  Navigator.of(context).pop();
                  showMessage(
                    context,
                    ok
                        ? 'Gekoppeld. Draag je horloge of ring \'s nachts, dan telt je slaap en HRV mee.'
                        : 'Geen toestemming gekregen. Je kunt het later opnieuw proberen.',
                  );
                },
                icon: const Icon(Icons.bedtime_outlined),
                label: const Text('Slaap, rusthartslag en HRV koppelen'),
              ),
              const SizedBox(height: 4),
              Text(
                'Via Health Connect (bijv. van Samsung Health, Garmin of Oura). Deze gegevens blijven op je telefoon.',
                style: TextStyle(color: RwColors.subtle, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  const _Mini({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
                FittedBox(fit: BoxFit.scaleDown, child: Text(value, maxLines: 1, style: TextStyle(fontWeight: FontWeight.w700, color: color == RwColors.muted ? RwColors.text : color))),
              ],
            ),
          ),
        ],
      );
}

/// Weekoverzicht van vorige week, maandag t/m woensdag op Vandaag (wegklikbaar).
class WeeklyReportCard extends ConsumerStatefulWidget {
  const WeeklyReportCard({super.key});

  @override
  ConsumerState<WeeklyReportCard> createState() => _WeeklyReportCardState();
}

class _WeeklyReportCardState extends ConsumerState<WeeklyReportCard> {
  static const _key = 'weekly_report_dismissed';
  String? _dismissed;
  bool _loaded = false;

  String get _thisWeek {
    final w = weekStart(DateTime.now());
    return '${w.year}-${w.month}-${w.day}';
  }

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) {
        setState(() {
          _dismissed = p.getString(_key);
          _loaded = true;
        });
      }
    }).catchError((_) {
      if (mounted) setState(() => _loaded = true);
    });
  }

  Future<void> _dismiss() async {
    setState(() => _dismissed = _thisWeek);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, _thisWeek);
    } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'today_card.dart'); }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    if (!_loaded || now.weekday > DateTime.wednesday || _dismissed == _thisWeek) return const SizedBox.shrink();
    final runs = ref.watch(activitiesProvider).value ?? const <Activity>[];
    if (runs.isEmpty) return const SizedBox.shrink();
    final plan = ref.watch(planProvider).value ?? const <PlanSession>[];
    final r = weeklyReport(runs, now, plan: plan, maxHr: HeartRateService.instance.maxHr.value, pausedWeeks: ref.watch(pausedWeeksProvider));
    final diff = r.avgKmBefore <= 0 ? null : (r.km - r.avgKmBefore) / r.avgKmBefore;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: RwCard(
        title: 'JE VORIGE WEEK',
        trailing: IconButton(
          tooltip: 'Verbergen tot volgende week',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.close, size: 18),
          onPressed: _dismiss,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(r.headline, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _Stat(label: 'Kilometers', value: r.km.toStringAsFixed(1).replaceAll('.', ','))),
                Expanded(child: _Stat(label: 'Runs', value: '${r.runs}')),
                Expanded(child: _Stat(label: 'Tijd', value: Fmt.duration(r.seconds))),
              ],
            ),
            const SizedBox(height: 10),
            if (diff != null)
              _Line(
                icon: diff >= 0 ? Icons.trending_up : Icons.trending_down,
                text: '${diff >= 0 ? '+' : ''}${(diff * 100).round()}% ten opzichte van je gemiddelde (${r.avgKmBefore.toStringAsFixed(1).replaceAll('.', ',')} km per week)',
              ),
            if (r.planTotal != null)
              _Line(icon: Icons.calendar_month_outlined, text: 'Schema: ${r.planDone} van ${r.planTotal} trainingen gedaan'),
            if (r.longest != null)
              _Line(icon: Icons.route_outlined, text: 'Langste run: ${Fmt.km(r.longest!.distanceMeters, decimals: 1)} op ${Fmt.date(r.longest!.startedAt)}'),
            if (r.easyShare != null)
              _Line(
                icon: Icons.balance,
                text: '${(r.easyShare! * 100).round()}% rustig gelopen${r.easyShare! < 0.6 ? ' – maak een paar runs rustiger' : ''}',
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
          // Krimpt mee bij grote letters (bijv. "2:07:00"), in plaats van uit beeld te vallen.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: OdometerIn(value, style: const TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, fontSize: 20, letterSpacing: -0.8)),
          ),
        ],
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: RwColors.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: TextStyle(color: RwColors.muted))),
          ],
        ),
      );
}

/// Aftellen naar je volgende wedstrijd, met verwachte tijd tegenover je doel (zoals de wedstrijdwidget van Garmin).
class RaceCountdownCard extends ConsumerWidget {
  const RaceCountdownCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final races = ref.watch(racesProvider).value ?? const <RaceEvent>[];
    final upcoming = races.where((r) => r.daysUntil >= 0 && r.daysUntil <= 120).toList()
      ..sort((a, b) => a.raceDate.compareTo(b.raceDate));
    if (upcoming.isEmpty) return const SizedBox.shrink();
    final race = upcoming.first;
    final runs = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final advice = adviseRace(race: race, activities: runs, profile: ref.watch(insightsProvider));
    final predicted = advice.baseFinishSeconds;
    final diff = predicted - race.goalTimeSeconds;
    final days = race.daysUntil;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: RwCard(
        onTap: race.id == null ? null : () => context.go('/me/races/${race.id}'),
        child: Row(
          children: [
            Column(mainAxisSize: MainAxisSize.min, children: [
              FlipDigits(text: days == 0 ? '!' : '$days'),
              const SizedBox(height: 4),
              Text(days == 0 ? 'vandaag' : (days == 1 ? 'dag' : 'dagen'),
                  style: TextStyle(color: RwColors.accent, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0)),
            ]),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(race.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('${Fmt.km(race.distanceMeters, decimals: 1)} · ${Fmt.date(race.raceDate)}', style: TextStyle(color: RwColors.subtle, fontSize: 13)),
                  const SizedBox(height: 6),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: 'Verwacht ', style: TextStyle(color: RwColors.muted)),
                    TextSpan(text: Fmt.duration(predicted), style: const TextStyle(fontWeight: FontWeight.w600)),
                    TextSpan(
                      text: diff.abs() < 15
                          ? ' · precies je doel'
                          : (diff < 0 ? ' · ${Fmt.duration(-diff)} sneller dan je doel' : ' · ${Fmt.duration(diff)} boven je doel'),
                      style: TextStyle(color: diff <= 15 ? RwColors.good : RwColors.warning, fontWeight: FontWeight.w600),
                    ),
                  ])),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: RwColors.subtle),
          ],
        ),
      ),
    );
  }
}

/// In december en begin januari: je jaar als verhaal staat klaar.
class YearStoryCard extends ConsumerWidget {
  const YearStoryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final inSeason = now.month == 12 || (now.month == 1 && now.day <= 15);
    if (!inSeason) return const SizedBox.shrink();
    final year = now.month == 1 ? now.year - 1 : now.year;
    final runs = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final n = runs.where((a) => a.startedAt.toLocal().year == year).length;
    if (n < 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        borderRadius: BorderRadius.circular(RwRadius.m),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openYearStory(context, year: year),
          child: Ink(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: LinearGradient(colors: [RwColors.accentDeep, RwColors.accent])),
            child: Row(children: [
              const Icon(Icons.auto_stories, color: Colors.black, size: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Jouw $year in runs', style: const TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, fontSize: 20, color: Colors.black, letterSpacing: -0.8)),
                  Text('$n runs. Bekijk je jaar als verhaal.', style: const TextStyle(color: Colors.black87)),
                ]),
              ),
              const Icon(Icons.play_circle_fill, color: Colors.black, size: 34),
            ]),
          ),
        ),
      ),
    );
  }
}
