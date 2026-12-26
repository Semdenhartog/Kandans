import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'kadans_effect_row.dart';
import '../../core/i18n.dart';
import '../../core/format.dart';
import '../../domain/run_title.dart';
import '../../domain/weather_correction.dart';
import '../../core/supabase.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/sync_service.dart';
import 'photo_wall_screen.dart';
import '../../shared/segmented.dart';
import '../../shared/first_tips.dart';
import '../../shared/film.dart';
import '../../shared/widgets.dart';
import 'runs_hub.dart';
import '../../data/services/weather_service.dart';
import '../../domain/best_efforts.dart';
import '../../domain/geo.dart';
import '../../domain/run_export.dart';
import '../../domain/run_file_import.dart';
import '../../domain/strava_archive.dart';
import '../profile/strava_archive_screen.dart';
import '../../domain/run_streams.dart';
import '../../domain/shoes.dart';
import '../../domain/run_filter.dart';
import '../../domain/run_helpers.dart';
import '../../domain/weekly_load.dart';
import '../record/record_run_screen.dart';
import '../routes/route_shape.dart';
import 'activity_detail_screen.dart';
import 'activity_providers.dart';
import 'fitness_screen.dart';
import 'run_insights_screens.dart';
import 'share_run_screen.dart';
import 'year_story_screen.dart';
import '../../data/services/run_pause_store.dart';
import '../../shared/nav_buttons.dart';
import '../challenges/goals_screen.dart';
import '../profile/pain_screen.dart' show openPainScreen;
import 'strength_screen.dart' show openStrength;
import 'log_kpi_grid.dart';

class ActivitiesScreen extends ConsumerStatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  ConsumerState<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends ConsumerState<ActivitiesScreen> {
  /// Moment dat de lijst verscheen (voor de instap-animatie).
  final _since = DateTime.now();

  final _fabExtended = ValueNotifier(true);
  final _listCtrl = ScrollController();

  @override
  void dispose() {
    _fabExtended.dispose();
    _listCtrl.dispose();
    super.dispose();
  }
  RunFilter _filter = const RunFilter();

  /// Runs die net "verwijderd" zijn maar nog terug kunnen (5 seconden).
  final _hidden = <String>{};

  /// Zoekterm (leeg = alles) en of het zoekveld open staat.
  String _query = '';
  bool _searching = false;

  /// Verwijderen zonder vraag vooraf: de run verdwijnt meteen, met 5 seconden om het ongedaan te maken.
  Future<void> _delete(Activity a) async {
    final id = a.id;
    if (id == null) return;
    HapticFeedback.mediumImpact();
    setState(() => _hidden.add(id));
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    var undone = false;
    final bar = messenger.showSnackBar(SnackBar(
      duration: Duration(seconds: 5),
      content: Text('Run van ${Fmt.date(a.startedAt)} verwijderd'),
      action: SnackBarAction(
        label: tr('Ongedaan maken'),
        onPressed: () {
          undone = true;
          if (mounted) setState(() => _hidden.remove(id));
        },
      ),
    ));
    await bar.closed;
    if (undone) return;
    try {
      await ref.read(repositoryProvider).deleteActivity(id);
      ref.invalidate(activitiesProvider);
    } catch (e) {
      if (mounted) {
        setState(() => _hidden.remove(id));
        showMessage(context, friendlyError(e), error: true);
      }
    } finally {
      _hidden.remove(id);
    }
  }

  Future<void> _export(bool gpx) async {
    final all = ref.read(activitiesProvider).value ?? <Activity>[];
    // Strava-runs exporteer je in Strava zelf; hier alleen je eigen runs.
    final runs = all.where((a) => a.source != 'strava').toList();
    if (runs.isEmpty) {
      showMessage(context, 'Er zijn nog geen eigen runs om te exporteren.');
      return;
    }
    final shoes = {for (final s in ref.read(shoesProvider).value ?? <Shoe>[]) if (s.id != null) s.id!: s.name};
    final routes = {for (final r in ref.read(routesProvider).value ?? <RunRoute>[]) if (r.id != null) r.id!: r.name};
    final date = DateTime.now().toIso8601String().substring(0, 10);
    final String text, name, mime;
    if (gpx) {
      if (!runs.any((a) => a.hasTrack)) {
        showMessage(context, 'Geen runs met een GPS-spoor om te exporteren.');
        return;
      }
      text = runsGpx(runs);
      name = 'runwise-sporen-$date.gpx';
      mime = 'application/gpx+xml';
    } else {
      text = runsCsv(runs, shoeNames: shoes, routeNames: routes);
      name = 'runwise-runs-$date.csv';
      mime = 'text/csv';
    }
    try {
      await SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(Uint8List.fromList(utf8.encode(text)), mimeType: mime, name: name)],
        subject: 'Mijn runs uit Kadans',
      ));
    } catch (e) {
      if (mounted) showMessage(context, 'Exporteren is niet gelukt: ${friendlyError(e)}', error: true);
    }
  }

  /// Een run uit een bestand (horloge, andere app) toevoegen, met tijden per km.
  Future<void> _import() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.any);
      if (file == null) return;
      final lower = file.name.toLowerCase();
      if (lower.endsWith('.zip')) {
        if (mounted) openStravaArchive(context);
        return;
      }
      final plain = lower.endsWith('.gz') ? lower.substring(0, lower.length - 3) : lower;
      if (!plain.endsWith('.gpx') && !plain.endsWith('.tcx') && !plain.endsWith('.fit')) {
        throw RunFileException('Kies een .gpx-, .tcx- of .fit-bestand.');
      }
      final bytes = await file.readAsBytes();
      final run = plain.endsWith('.gpx') && !lower.endsWith('.gz')
          ? parseRunFile(utf8.decode(bytes, allowMalformed: true))
          : parseStravaArchiveFile(lower, bytes);
      final existing = ref.read(activitiesProvider).value ?? <Activity>[];
      if (existing.any((a) => a.startedAt.difference(run.start).inMinutes.abs() < 20)) {
        if (mounted) showMessage(context, 'Deze run staat er al in (rond hetzelfde tijdstip).');
        return;
      }
      if (mounted) showMessage(context, 'Run importeren…');
      HourWeather? w;
      final first = run.track.isNotEmpty ? run.track.first : null;
      if (first != null) w = await ref.read(weatherServiceProvider).historical(first.lat, first.lon, run.start);
      final shoes = ref.read(shoesProvider).value ?? <Shoe>[];
      final repo = ref.read(repositoryProvider);
      final id = await repo.addActivityReturningId(Activity(
        startedAt: run.start,
        distanceMeters: double.parse(run.distanceMeters.toStringAsFixed(1)),
        movingTimeSeconds: run.movingSeconds,
        source: 'manual',
        averageHeartRate: run.averageHeartRate,
        elevationGainMeters: run.elevationGain,
        temperatureCelsius: w?.temperature,
        feelsLikeCelsius: w?.feelsLike,
        windSpeedKmh: w?.windSpeed,
        windDirectionDegrees: w?.windDirection,
        humidityPct: w?.humidity,
        trackPolyline: run.track.length >= 2 ? encodePolyline(run.track) : null,
        shoeId: defaultShoe(shoes)?.id,
      ));
      final streams = RunStreams.fromJson(run.streams);
      await repo
          .setActivityStreams(id, run.streams, bestEfforts: streams == null ? null : bestEffortsToJson(bestEfforts(streams)))
          .catchError((Object _) {});
      if (run.track.isNotEmpty && run.elevationGain == null) repo.improveElevation(id, run.streams).ignore();
      ref.invalidate(activitiesProvider);
      await ref.read(syncServiceProvider).autoLinkRuns().catchError((_) => 0);
      if (!mounted) return;
      showMessage(context, 'Run van ${Fmt.date(run.start)} toegevoegd (${Fmt.km(run.distanceMeters, decimals: 2)}).');
      context.go('/runs/$id');
    } on RunFileException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } catch (e) {
      if (mounted) showMessage(context, 'Importeren is niet gelukt: ${friendlyError(e)}', error: true);
    }
  }

  Future<void> _openFilter() async {
    final f = await showModalBottomSheet<RunFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(initial: _filter),
    );
    if (f != null) setState(() => _filter = f);
  }

  @override
  Widget build(BuildContext context) {
    final activities = ref.watch(activitiesProvider);
    final records = ref.watch(recordsProvider);
    final active = _filter.activeCount;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _searching
          ? AppBar(
              automaticallyImplyLeading: false,
              title: TextField(
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: tr('Zoek op naam, route, notitie of datum'),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(fontSize: 17),
                onChanged: (v) => setState(() => _query = v),
              ),
              actions: [
                IconButton(
                  tooltip: active == 0 ? tr('Runs filteren') : trf('Filters ({n} aan)', {'n': '$active'}),
                  icon: Badge(isLabelVisible: active > 0, label: Text('$active'), child: const Icon(Icons.tune)),
                  onPressed: _openFilter,
                ),
                IconButton(
                  tooltip: tr('Zoeken sluiten'),
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() {
                    _searching = false;
                    _query = '';
                  }),
                ),
              ],
            )
          : null,
      body: Column(children: [
        Expanded(child: FabScrollWatcher(
        extended: _fabExtended,
        child: activities.when(
        loading: () => LoadingView(),
        error: (e, _) => ErrorView(
          message: friendlyError(e),
          onRetry: () => ref.invalidate(activitiesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.directions_run,
              film: Film.donker,
              title: tr('Hier komt je eerste run.'),
              message: tr('Tik op de ronde knop om te starten, of koppel je horloge of Strava bij Ik. Na acht runs weet Kadans bij welk weer jij het snelst bent.'),
              actionLabel: tr('Eerste run toevoegen'),
              onAction: () => context.go('/runs/new'),
            );
          }
          final q = _query.trim().toLowerCase();
          final routeList = ref.watch(routesProvider).value ?? <RunRoute>[];
          final routesById = {for (final r in routeList) if (r.id != null) r.id!: r};
          final shown = _filter.apply(list).where((a) {
            if (_hidden.contains(a.id)) return false;
            if (q.isEmpty) return true;
            final rn = a.routeId == null ? '' : (routesById[a.routeId]?.name ?? '');
            final hay = [
              runTitle(a, routeName: rn.isEmpty ? null : rn),
              rn,
              a.note ?? '',
              Fmt.date(a.startedAt),
              Fmt.dateLong(a.startedAt),
            ].join(' ').toLowerCase();
            return q.split(' ').where((w) => w.isNotEmpty).every(hay.contains);
          }).toList();
          final km = shown.fold<double>(0, (s, a) => s + a.distanceMeters);
          final routeNames = {for (final r in ref.watch(routesProvider).value ?? <RunRoute>[]) if (r.id != null) r.id!: r.name};
          // Runs per week, met een kopje per week.
          final rows = <Object>[];
          DateTime? week;
          for (final a in shown) {
            final w = weekStart(a.startedAt);
            if (w != week) {
              week = w;
              final inWeek = shown.where((x) => weekStart(x.startedAt) == w);
              rows.add((start: w, km: inWeek.fold<double>(0, (s, x) => s + x.distanceMeters / 1000), runs: inWeek.length));
            }
            rows.add(a);
          }
          return BackToTop(controller: _listCtrl, child: RefreshIndicator(
            onRefresh: () async {
              try {
                await ref.read(syncServiceProvider).syncAll(force: true);
              } catch (e) {
                if (context.mounted) showMessage(context, friendlyError(e), error: true);
              }
              ref.invalidate(activitiesProvider);
              await ref.read(activitiesProvider.future);
            },
            child: ListView.separated(
              controller: _listCtrl,
              physics: AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(bottom: 40),
              itemCount: rows.length + 2,
              separatorBuilder: (_, _) => SizedBox.shrink(),
              itemBuilder: (context, i) => StaggerIn(index: i, since: _since, child: Builder(builder: (context) {
                if (i == 0) {
                  if (_searching) return SizedBox.shrink();
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _Overview(
                      activities: list,
                      top: Row(children: [
                        Expanded(child: Text(tr('Logboek'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
                        IconButton(tooltip: tr('Zoeken en filteren'), icon: Badge(isLabelVisible: active > 0, label: Text('$active'), child: Icon(Icons.search)), onPressed: () => setState(() => _searching = true)),
                        IconButton(tooltip: tr('Run toevoegen'), icon: Icon(Icons.add), onPressed: () => context.go('/runs/new')),
                        MeButton(),
                      ]),
                      onAll: () => openRunsHub(context, onImport: _import, onExport: _export),
                    ),
                    FirstTip(id: 'runs', icon: Icons.directions_run, text: tr('Tik op een run voor kaart, tussentijden en weer. Houd een run ingedrukt om hem te delen of te verwijderen.')),
                  ]);
                }
                if (i == 1) {
                  if (_filter.isEmpty) return SizedBox.shrink();
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20, 6, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${shown.length} van ${list.length} runs, ${Fmt.km(km, decimals: 0)}',
                            style: RwText.overline,
                          ),
                        ),
                        if (!_filter.isEmpty)
                          TextButton(onPressed: () => setState(() => _filter = const RunFilter()), child: Text(tr('Wis filters'))),
                      ],
                    ),
                  );
                }
                final row = rows[i - 2];
                if (row is ({DateTime start, double km, int runs})) {
                  return _WeekHeader(start: row.start, km: row.km, runs: row.runs);
                }
                final a = row as Activity;
                final route = a.routeId == null ? null : routesById[a.routeId];
                return _ActivityTile(
                  activity: a,
                  routeName: a.routeId == null ? null : routeNames[a.routeId],
                  badges: records.badgesFor(a),
                  onTap: a.id == null ? null : () => context.go('/runs/${a.id}'),
                  onDelete: () => _delete(a),
                  onRunAgain: route == null ? null : () => openRecorder(context, route: route),
                  onShare: () => openShareRun(context, a, route: route, badges: records.badgesFor(a)),
                );
              })),
            ),
          ));
        },
      ),
      )),
      ]),
    );
  }
}

/// Bovenaan Runs: de week in bolletjes (zoals Runna) en totalen per week, maand of jaar.
class _Overview extends ConsumerStatefulWidget {
  const _Overview({required this.activities, required this.top, required this.onAll});
  final List<Activity> activities;
  final Widget top;
  final VoidCallback onAll;

  @override
  ConsumerState<_Overview> createState() => _OverviewState();
}

class _OverviewState extends ConsumerState<_Overview> {
  Period _period = Period.week;
  double? _goalKm;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final g = p.getDouble('week_goal_km');
      if (mounted && g != null && g > 0) setState(() => _goalKm = g);
    }).ignore();
  }

  Future<void> _setGoal() async {
    // Gemiddelde van de laatste 4 hele weken, voor de voorstellen.
    final now = DateTime.now();
    final weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
    final from = weekStart.subtract(Duration(days: 28));
    final avg = widget.activities
            .where((a) => !a.startedAt.toLocal().isBefore(from) && a.startedAt.toLocal().isBefore(weekStart))
            .fold<double>(0, (t, a) => t + a.distanceMeters / 1000) /
        4;
    final ideas = weekGoalSuggestions(avg);
    var km = (_goalKm ?? (avg >= 3 ? ideas[1] : 20)).round();
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(tr('Weekdoel')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr('Hoeveel kilometer wil je per week lopen?'), style: TextStyle(color: RwColors.muted)),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(tooltip: tr('1 kilometer minder'), onPressed: () => set(() => km = (km - 1).clamp(1, 300)), icon: Icon(Icons.remove_circle_outline)),
                  Text('$km km', style: TextStyle(fontFamily: RwFonts.display, fontSize: 30, fontWeight: FontWeight.w500, letterSpacing: -1.2)),
                  IconButton(tooltip: tr('1 kilometer meer'), onPressed: () => set(() => km = (km + 1).clamp(1, 300)), icon: Icon(Icons.add_circle_outline)),
                ],
              ),
              SizedBox(height: 8),
              Text(avg >= 3 ? 'Je liep de laatste 4 weken gemiddeld ${avg.toStringAsFixed(1).replaceAll('.', ',')} km. Voorstellen:' : 'Voorstellen om mee te beginnen:',
                  textAlign: TextAlign.center, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
              SizedBox(height: 8),
              Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                for (final (i, g) in ideas.indexed)
                  ChoiceChip(
                    label: Text('${g.round()} km${i == 0 ? ' · rustig' : (i == 1 ? ' · gewoon' : ' · groeien')}'),
                    selected: km == g.round(),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      set(() => km = g.round());
                    },
                  ),
              ]),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, 0), child: Text(tr('Geen doel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, km), child: Text(tr('Opslaan'))),
          ],
        ),
      ),
    );
    if (result == null) return;
    setState(() => _goalKm = result == 0 ? null : result.toDouble());
    final p = await SharedPreferences.getInstance();
    await p.setDouble('week_goal_km', result.toDouble());
  }

  static const _months = ['jan', 'feb', 'mrt', 'apr', 'mei', 'jun', 'jul', 'aug', 'sep', 'okt', 'nov', 'dec'];
  static const _days = ['ma', 'di', 'wo', 'do', 'vr', 'za', 'zo'];

  String _barLabel(PeriodTotal t, bool current) {
    if (current) return switch (_period) { Period.week => 'nu', Period.month => _months[t.start.month - 1], Period.year => '${t.start.year}' };
    return switch (_period) {
      Period.week => '${t.start.day}/${t.start.month}',
      Period.month => _months[t.start.month - 1],
      Period.year => '${t.start.year}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final runs = widget.activities;
    final now = DateTime.now();
    final strip = weekStrip(runs, now);
    final totals = periodTotals(runs, now, _period, count: switch (_period) { Period.week => 8, Period.month => 12, Period.year => 5 });
    final cur = totals.last;
    final check = loadCheck(runs, now);
    final streak = weekStreak(runs, now, paused: ref.watch(pausedWeeksProvider));
    final pausedNow = ref.watch(currentPauseProvider) != null;
    final maxKm = totals.map((w) => w.km).fold<double>(0, (a, b) => a > b ? a : b);
    final weekKm = strip.fold<double>(0, (s, d) => s + d.km);
    final msg = check.message;
    final periodWord = switch (_period) { Period.week => 'deze week', Period.month => 'deze maand', Period.year => 'dit jaar' };
    final goal = _goalKm;
    String num1(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
    final hero = FilmHero(
      film: Film.bos,
      height: 330,
      size: 100,
      top: widget.top,
      title: num1(weekKm),
      sub: goal == null
          ? tr('kilometer deze week.')
          : weekKm >= goal
              ? trf('kilometer deze week. Je doel van {km} km is gehaald.', {'km': '${goal.round()}'})
              : trf('kilometer deze week. Nog {km} tot je doel.', {'km': num1(goal - weekKm)}),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      hero,
      Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (goal != null) LinearProgressIndicator(value: (weekKm / goal).clamp(0, 1).toDouble(), color: RwColors.spark),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(style: TextButton.styleFrom(padding: EdgeInsets.zero), onPressed: _setGoal, child: Text(goal == null ? tr('Stel een weekdoel in') : tr('Weekdoel wijzigen'))),
          ),
          Semantics(
            label: 'Deze week: ${[for (final d in strip) if (d.runs > 0) '${_days[d.date.weekday - 1]} ${num1(d.km)} km'].join(', ')}.',
            excludeSemantics: true,
            child: Row(children: [
              for (final d in strip)
                Expanded(
                  child: Column(children: [
                    Text(_days[d.date.weekday - 1],
                        style: TextStyle(fontSize: 14, color: d.isToday ? RwColors.text : RwColors.subtle, fontWeight: d.isToday ? FontWeight.w700 : FontWeight.w400)),
                    const SizedBox(height: 4),
                    FittedBox(
                      child: Text(d.runs > 0 ? num1(d.km) : (d.isFuture ? ' ' : '–'),
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: d.runs > 0 ? RwColors.text : RwColors.bar)),
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 14),
          if (msg != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(msg, style: TextStyle(fontSize: 16, height: 1.42, color: check.tooFast ? RwColors.warning : RwColors.muted)),
            )
          else if (streak >= 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                  pausedNow
                      ? trf('{n} weken op rij gelopen. Dat blijft staan tijdens je pauze.', {'n': '$streak'})
                      : trf('{n} weken op rij gelopen.', {'n': '$streak'}),
                  style: TextStyle(fontSize: 16, color: RwColors.muted)),
            ),
          Divider(height: 1),
          FilmRow(title: tr('Alles over je runs'), sub: tr('Records, fitheid, foto\'s en meer'), onTap: widget.onAll),
          KadansEffectRow(),
          const SizedBox(height: 22),
          RwSegmented<Period>(
            items: [
              (value: Period.week, label: tr('Week'), icon: null),
              (value: Period.month, label: tr('Maand'), icon: null),
              (value: Period.year, label: tr('Jaar'), icon: null),
            ],
            selected: _period,
            onChanged: (p) => setState(() => _period = p),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: StatTile(label: tr('Afstand'), value: Fmt.km(cur.km * 1000, decimals: cur.km >= 100 ? 0 : 1))),
              SizedBox(width: 8),
              Expanded(child: StatTile(label: tr('Runs'), value: '${cur.runs}')),
              SizedBox(width: 8),
              Expanded(child: StatTile(label: tr('Tijd'), value: Fmt.duration(cur.seconds))),
              SizedBox(width: 8),
              Expanded(child: StatTile(label: tr('Tempo'), value: cur.paceSecPerKm <= 0 ? '–' : Fmt.pace(cur.paceSecPerKm).replaceAll(' /km', ''))),
            ],
          ),
          SizedBox(height: 16),
          Semantics(
            label: 'Kilometers per ${_period == Period.week ? 'week' : _period == Period.month ? 'maand' : 'jaar'}: '
                '${totals.map((w) => w.km.round()).join(', ')}. Laatste is $periodWord.',
            excludeSemantics: true,
            child: SizedBox(
              // Meegroeien met grotere letters, anders vallen de labels eraf.
              height: 70 + 40 * MediaQuery.textScalerOf(context).scale(10) / 10,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, w) in totals.indexed)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            FittedBox(
                              child: Text(w.km < 0.5 ? '' : '${w.km.round()}',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: i == totals.length - 1 ? RwColors.text : RwColors.subtle,
                                      fontWeight: FontWeight.w600)),
                            ),
                            SizedBox(height: 3),
                            // Groeit bij openen omhoog; huidige periode in oranje verloop met gloed.
                            TweenAnimationBuilder<double>(
                              key: ValueKey('$_period$i'),
                              tween: Tween(begin: 3, end: maxKm <= 0 ? 3 : 3 + 54 * (w.km / maxKm)),
                              duration: Duration(milliseconds: 550 + 45 * i),
                              curve: Curves.easeOutCubic,
                              builder: (_, h, _) => Container(
                                height: h,
                                color: i == totals.length - 1 ? RwColors.spark : RwColors.bar,
                              ),
                            ),
                            SizedBox(height: 4),
                            FittedBox(
                              child: Text(_barLabel(w, i == totals.length - 1),
                                  style: TextStyle(fontSize: 13, color: RwColors.subtle)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    ]);
  }
}

/// Filteren op afstand, bron, route, schoen, wind en notities.
class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet({required this.initial});
  final RunFilter initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late RunFilter _f = widget.initial;

  static const _sources = {
    'runwise': 'Opgenomen in Kadans',
    'strava': 'Strava',
    'health_connect': 'Horloge',
    'manual': 'Met de hand',
  };

  Widget _label(String t) => Padding(
        padding: EdgeInsets.only(top: 16, bottom: 8),
        child: Text(calmCase(t), style: RwText.overline),
      );

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(routesProvider).value ?? <RunRoute>[];
    final shoes = ref.watch(shoesProvider).value ?? <Shoe>[];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(tr('Runs filteren'), style: TextStyle(fontFamily: RwFonts.display, fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: -0.8)),
              _label('AFSTAND'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final b in DistanceBand.values)
                  ChoiceChip(label: Text(b.label), selected: _f.band == b, onSelected: (_) => setState(() => _f = _f.copyWith(band: b))),
              ]),
              _label('BRON'),
              Wrap(spacing: 8, runSpacing: 8, children: [
                ChoiceChip(label: Text(tr('Alles')), selected: _f.source == null, onSelected: (_) => setState(() => _f = _f.copyWith(source: () => null))),
                for (final e in _sources.entries)
                  ChoiceChip(label: Text(e.value), selected: _f.source == e.key, onSelected: (_) => setState(() => _f = _f.copyWith(source: () => e.key))),
              ]),
              if (routes.isNotEmpty) ...[
                _label('ROUTE'),
                DropdownButtonFormField<String?>(
                  initialValue: routes.any((r) => r.id == _f.routeId) ? _f.routeId : null,
                  isExpanded: true,
                  decoration: InputDecoration(isDense: true),
                  items: [
                    DropdownMenuItem<String?>(value: null, child: Text(tr('Alle routes'))),
                    for (final r in routes) DropdownMenuItem<String?>(value: r.id, child: Text(r.name, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setState(() => _f = _f.copyWith(routeId: () => v)),
                ),
              ],
              if (shoes.isNotEmpty) ...[
                _label('SCHOEN'),
                DropdownButtonFormField<String?>(
                  initialValue: shoes.any((s) => s.id == _f.shoeId) ? _f.shoeId : null,
                  isExpanded: true,
                  decoration: InputDecoration(isDense: true),
                  items: [
                    DropdownMenuItem<String?>(value: null, child: Text(tr('Alle schoenen'))),
                    for (final s in shoes) DropdownMenuItem<String?>(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis)),
                  ],
                  onChanged: (v) => setState(() => _f = _f.copyWith(shoeId: () => v)),
                ),
              ],
              SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr('Alleen met veel wind')),
                subtitle: Text(tr('20 km/u of meer')),
                value: _f.windyOnly,
                onChanged: (v) => setState(() => _f = _f.copyWith(windyOnly: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(tr('Alleen met gevoel of notitie')),
                value: _f.withNote,
                onChanged: (v) => setState(() => _f = _f.copyWith(withNote: v)),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(onPressed: () => Navigator.pop(context, RunFilter()), child: Text(tr('Wissen'))),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(onPressed: () => Navigator.pop(context, _f), child: Text(tr('Toon runs'))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titel van een run: automatisch op weer, moment en afstand (zie [smartTitle]).
String runTitle(Activity a, {String? routeName}) =>
    (a.title ?? '').trim().isNotEmpty ? a.title!.trim() : smartTitle(a, routeName: routeName, fill: (t, v) => trf(t, v));

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.badges, required this.onTap, required this.onDelete, this.routeName, this.onRunAgain, this.onShare});
  final VoidCallback? onRunAgain;
  final VoidCallback? onShare;
  final Activity activity;
  final List<String> badges;
  final VoidCallback? onTap;
  final VoidCallback onDelete;
  final String? routeName;

  /// Snelmenu bij lang drukken: openen, opnieuw lopen, delen, verwijderen.
  Future<void> _menu(BuildContext context) async {
    HapticFeedback.mediumImpact();
    final pick = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(Icons.open_in_new),
            title: Text(tr('Openen')),
            onTap: () => Navigator.pop(ctx, 'open'),
          ),
          if (onRunAgain != null)
            ListTile(
              leading: Icon(Icons.replay, color: RwColors.accent),
              title: Text('Loop ${routeName ?? 'deze route'} opnieuw'),
              subtitle: Text(tr('Met de route op je scherm en tegen je record')),
              onTap: () => Navigator.pop(ctx, 'again'),
            ),
          if (onShare != null)
            ListTile(
              leading: Icon(Icons.ios_share),
              title: Text(tr('Delen')),
              onTap: () => Navigator.pop(ctx, 'share'),
            ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: RwColors.danger),
            title: Text(tr('Verwijderen'), style: TextStyle(color: RwColors.danger)),
            subtitle: Text(tr('Je kunt het nog 5 seconden ongedaan maken')),
            onTap: () => Navigator.pop(ctx, 'delete'),
          ),
        ]),
      ),
    );
    switch (pick) {
      case 'open':
        onTap?.call();
      case 'again':
        onRunAgain?.call();
      case 'share':
        onShare?.call();
      case 'delete':
        onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = activity;
    final sourceIcon = switch (a.source) {
      'strava' => Icons.sync,
      'health_connect' => Icons.watch_outlined,
      'runwise' => Icons.gps_fixed,
      _ => Icons.edit_note,
    };
    final sub = [
      '${Fmt.date(a.startedAt)}, ${Fmt.pace(a.paceSecondsPerKm)}',
      if (a.temperatureCelsius != null) Fmt.temp(a.temperatureCelsius),
    ].join(', ');
    return InkWell(
      onTap: onTap,
      onLongPress: () => _menu(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: RwColors.border))),
        child: Row(children: [
          SizedBox(
            width: 56,
            height: 56,
            child: a.hasTrack ? RouteShape(polyline: a.trackPolyline!, strokeWidth: 2.4) : Icon(sourceIcon, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(runTitle(a, routeName: routeName), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, color: RwColors.subtle)),
              if (badges.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(badges.take(2).join(', '), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: RwColors.spark)),
                ),
            ]),
          ),
          const SizedBox(width: 12),
          Text(Fmt.km(a.distanceMeters, decimals: 1).replaceAll(' km', ''), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500, letterSpacing: -0.8)),
        ]),
      ),
    );
  }
}

/// Kopje boven de runs van één week.
class _WeekHeader extends StatelessWidget {
  const _WeekHeader({required this.start, required this.km, required this.runs});
  final DateTime start;
  final double km;
  final int runs;

  @override
  Widget build(BuildContext context) {
    final thisWeek = weekStart(DateTime.now());
    final diff = (thisWeek.difference(start).inHours / 24 / 7).round();
    final label = diff == 0 ? 'DEZE WEEK' : (diff == 1 ? 'VORIGE WEEK' : 'WEEK VAN ${Fmt.date(start).toUpperCase()}');
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 28, 20, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(calmCase(label), style: RwText.overline),
          ),
          Text('${km.toStringAsFixed(1).replaceAll('.', ',')} km',
              style: TextStyle(fontSize: 15, color: RwColors.subtle)),
        ],
      ),
    );
  }
}
