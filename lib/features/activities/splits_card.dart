import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/supabase.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/heart_rate_service.dart';
import '../../domain/best_efforts.dart';
import '../../domain/decoupling.dart';
import '../../domain/geo.dart';
import '../../domain/route_geometry.dart';
import '../../domain/run_recorder.dart' show GpsQuality;
import '../../domain/run_streams.dart';
import '../../domain/training_load.dart';
import '../../domain/zones.dart';
import 'run_chart.dart';
import 'zones_donut.dart';
import '../../shared/widgets.dart';
import '../routes/route_map.dart' show RouteMap, windColor;

/// Tijden per kilometer en een grafiek van tempo, hoogte en hartslag (runs uit Strava).
class SplitsCard extends ConsumerStatefulWidget {
  const SplitsCard({super.key, required this.activity});
  final Activity activity;

  @override
  ConsumerState<SplitsCard> createState() => _SplitsCardState();
}

class _SplitsCardState extends ConsumerState<SplitsCard> {
  Activity get activity => widget.activity;

  /// Tussentijden per zoveel meter (400 m, 1 km, 1 mijl of 5 km).
  double _every = 1000;

  /// Kaart gekleurd op tempo (false) of hartslag (true), punt 31.
  bool _mapHr = false;

  static const _slow = runSlowColor, _fast = runFastColor;

  /// Kaart van de run, gekleurd op tempo of hartslag (zoals Strava en Garmin).
  List<Widget> _colorMap(RunStreams s) {
    final poly = activity.trackPolyline;
    if (poly == null || poly.isEmpty) return const [];
    final hrOk = valueSegments(s, heartRate: true).isNotEmpty;
    final useHr = _mapHr && hrOk;
    final colored = coloredRunSegments(s, heartRate: useHr);
    if (colored.isEmpty) return const [];
    return [
      SizedBox(
        height: 190,
        child: RouteMap(
          polyline: poly,
          compact: true,
          interactive: false,
          showLayerToggle: false,
          showLegend: false,
          colorSegments: colored,
        ),
      ),
      const SizedBox(height: 8),
      Row(children: [
        Container(
          width: 90,
          height: 6,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(RwRadius.s), gradient: const LinearGradient(colors: [_slow, Color(0xFFFFFFFF), _fast])),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(useHr ? tr('lage → hoge hartslag') : tr('rustig → snel'),
              style: TextStyle(color: RwColors.muted, fontSize: 13)),
        ),
        if (hrOk)
          SegmentedButton<bool>(
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: false, label: Text(tr('Tempo'))),
              ButtonSegment(value: true, label: Text(tr('Hartslag'))),
            ],
            selected: {useHr},
            onSelectionChanged: (v) => setState(() => _mapHr = v.first),
          ),
      ]),
      const SizedBox(height: 14),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final a = activity;
    final async = ref.watch(activityStreamsProvider(a.id!));
    return RwCard(
      title: _every == 1000 ? 'PER KILOMETER' : '${tr('TUSSENTIJDEN')} · ${splitDistanceLabel(_every).toUpperCase()}',
      child: async.when(
        loading: () => Row(
          children: [
            SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            SizedBox(width: 10),
            Text('Tijden per km laden…', style: TextStyle(color: RwColors.muted)),
          ],
        ),
        error: (e, _) => Row(
          children: [
            Expanded(child: Text(friendlyError(e), style: TextStyle(color: RwColors.muted))),
            TextButton(onPressed: () => ref.invalidate(activityStreamsProvider(a.id!)), child: const Text('Opnieuw')),
          ],
        ),
        data: (json) {
          final s = RunStreams.fromJson(json);
          if (s == null) {
            return Text('Voor deze run zijn geen tijden per km beschikbaar.', style: TextStyle(color: RwColors.muted));
          }
          final splits = splitsOf(s, every: _every);
          final ex = extremes(splits);
          final hasHr = splits.any((x) => x.heartRate != null);
          final hasEle = splits.any((x) => x.elevationGain != null);
          final hasCad = splits.any((x) => x.cadence != null);
          // Windkolom alleen als we de looprichting én het weer kennen (anders een lege kolom).
          final hasWind = a.windDirectionDegrees != null && a.windSpeedKmh != null && splits.any((x) => x.bearing != null);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._colorMap(s),
              RunChart(streams: s),
              const SizedBox(height: 6),
              Row(
                children: [
                  _legend(RwColors.accent, 'tempo'),
                  if (s.altitude != null) _legend(RwColors.bar, 'hoogte'),
                  if (s.heartRate != null) _legend(RwColors.danger, 'hartslag'),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  for (final e in splitDistances)
                    if (e <= s.totalDistance || e == 1000)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(splitDistanceLabel(e)),
                          selected: _every == e,
                          onSelected: (_) => setState(() => _every = e),
                        ),
                      ),
                ]),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(width: 44, child: Text(_every == 1000 ? 'km' : '#', style: _head)),
                  Expanded(child: Text(_every == 1000 ? 'tempo' : tr('tijd · tempo'), style: _head)),
                  if (hasCad) SizedBox(width: 52, child: Text(tr('cadans'), style: _head, textAlign: TextAlign.right)),
                  if (hasHr) SizedBox(width: 52, child: Text('hart', style: _head, textAlign: TextAlign.right)),
                  if (hasEle) SizedBox(width: 52, child: Text('omhoog', style: _head, textAlign: TextAlign.right)),
                  if (hasWind) SizedBox(width: 72, child: Text('wind', style: _head, textAlign: TextAlign.right)),
                ],
              ),
              const Divider(height: 12),
              for (final sp in splits) _row(sp, ex, hasHr, hasEle, hasWind, hasCad, _avgPace(splits)),
              const SizedBox(height: 6),
              Text('${switch (a.source) { 'strava' => 'Gegevens via Strava', 'manual' => 'Uit een geïmporteerd bestand', _ => 'Opgenomen met Kadans' }}.${hasWind ? ' Wind = het weer bij de start van je run.' : ''}${s.baroAltitude != null ? ' Hoogtemeters gemeten met de barometer van je telefoon.' : ''}${s.cadence != null ? ' Cadans van je loopsensor.' : ''}',
                  style: TextStyle(color: RwColors.subtle, fontSize: 13)),
              if (GpsQuality.fromJson(s.gpsQuality) case final q?) ...[
                const SizedBox(height: 2),
                Text(q.text, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
              ],
              ..._efforts(s, ref),
              ..._drift(s),
              ..._zones(s, ref),
            ],
          );
        },
      ),
    );
  }

  /// Snelste stukken binnen deze run, met een kroontje als het je snelste ooit is.
  List<Widget> _efforts(RunStreams s, WidgetRef ref) {
    if (_every != 1000) return const [];
    final list = bestEfforts(s);
    if (list.isEmpty) return const [];
    final all = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final overall = bestOverall([
      for (final x in all)
        if (x.id != null && x.bestEfforts != null && x.id != activity.id) (id: x.id!, efforts: x.bestEfforts!),
    ]);
    return [
      const Divider(height: 28),
      Text('SNELSTE STUKKEN', style: _head),
      const SizedBox(height: 8),
      for (final b in list)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(width: 110, child: Text(b.label, style: const TextStyle(fontWeight: FontWeight.w600))),
              Expanded(child: Text(Fmt.duration(b.seconds), style: const TextStyle(fontWeight: FontWeight.w700))),
              Text(Fmt.pace(b.paceSecPerKm), style: TextStyle(color: RwColors.muted)),
              if ((overall[b.meters.round()]?.seconds ?? double.infinity) > b.seconds + 0.5) ...[
                const SizedBox(width: 8),
                Tooltip(
                  message: 'Je snelste ooit op deze afstand',
                  child: Icon(Icons.emoji_events, color: RwColors.accent, size: 18),
                ),
              ],
            ],
          ),
        ),
    ];
  }

  /// Hartslagdrift (aerobe ontkoppeling) bij een gelijkmatige duurloop.
  List<Widget> _drift(RunStreams s) {
    if (_every != 1000) return const [];
    final d = decouplingOf(s);
    if (d == null) return const [];
    final c = d.percent < 5 ? RwColors.good : (d.percent < 10 ? RwColors.accentLight : RwColors.warning);
    return [
      const Divider(height: 28),
      Text(tr('HARTSLAGDRIFT'), style: _head),
      const SizedBox(height: 8),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${d.percent.toStringAsFixed(1).replaceAll('.', ',')}%',
            style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: 26, fontWeight: FontWeight.w500, color: c, letterSpacing: -1.0)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${tr(d.verdict)} ${trf('Eerste helft gemiddeld {a} bpm, tweede helft {b} bpm.', {'a': d.firstHr.round(), 'b': d.secondHr.round()})}',
            style: TextStyle(color: RwColors.muted, height: 1.4),
          ),
        ),
      ]),
    ];
  }

  static List<Color> get _zoneColors => [for (var z = 1; z <= 5; z++) rwZoneColor(z)];

  /// Hoeveel tijd je in elke zone liep (hartslag als die er is, anders tempo).
  List<Widget> _zones(RunStreams s, WidgetRef ref) {
    final all = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final z = heartRateZoneTimes(s, HeartRateService.instance.maxHr.value) ?? paceZoneTimes(s, estimateThresholdPace(all));
    if (z == null) return const [];
    final total = z.total;
    var top = 0;
    for (var i = 1; i < 5; i++) {
      if (z.seconds[i] > z.seconds[top]) top = i;
    }
    return [
      const Divider(height: 28),
      Text('TIJD IN ZONES · ${z.byHeartRate ? 'HARTSLAG' : 'TEMPO'}', style: _head),
      const SizedBox(height: 10),
      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Semantics(
          label: [for (var i = 0; i < 5; i++) '${z.names[i]} ${Fmt.duration(z.seconds[i])}'].join(', '),
          excludeSemantics: true,
          child: ZonesDonut(seconds: z.seconds, colors: _zoneColors, center: '${(z.seconds[top] / total * 100).round()}%', caption: z.names[top].toLowerCase()),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(children: [
            for (var i = 4; i >= 0; i--)
              if (z.seconds[i] >= 30)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: _zoneColors[i], borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Z${i + 1} ${z.names[i]}', maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text(Fmt.duration(z.seconds[i]), style: TextStyle(fontWeight: FontWeight.w600, fontFeatures: rwTnum)),
                  ]),
                ),
          ]),
        ),
      ]),
    ];
  }

  static TextStyle get _head => TextStyle(color: RwColors.subtle, fontSize: 13, fontWeight: FontWeight.w600);

  Widget _legend(Color c, String label) => Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 12, height: 4, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
        ]),
      );

  /// Gemiddeld tempo over de hele stukken (voor de kleuren per regel).
  static double? _avgPace(List<KmSplit> splits) {
    final full = splits.where((x) => !x.partial).toList();
    if (full.length < 2) return null;
    final m = full.fold<double>(0, (a, x) => a + x.meters), t = full.fold<double>(0, (a, x) => a + x.seconds);
    return m <= 0 ? null : t / (m / 1000);
  }

  Widget _row(KmSplit sp, ({KmSplit? fastest, KmSplit? slowest}) ex, bool hasHr, bool hasEle, bool hasWind, bool hasCad, double? avg) {
    // Sneller dan gemiddeld = groen, trager = oranje, binnen 3 s = neutraal (zoals de tabel van Garmin).
    final diff = avg == null || sp.partial ? null : (sp.paceSecPerKm - avg).round();
    final tint = diff == null || diff.abs() <= 3 ? RwColors.accent : (diff < 0 ? RwColors.good : RwColors.warning);
    final a = activity;
    final cls = sp.bearing == null || a.windDirectionDegrees == null || a.windSpeedKmh == null
        ? null
        : classifyWind(sp.bearing!, a.windSpeedKmh!, a.windDirectionDegrees!);
    final windText = switch (cls) {
      WindClass.head => 'tegen',
      WindClass.tail => 'mee',
      WindClass.side => 'zij',
      WindClass.calm => 'rustig',
      null => '',
    };
    final isFast = identical(sp, ex.fastest), isSlow = identical(sp, ex.slowest);
    // Balkje achter de regel: hoe langer, hoe sneller deze kilometer (snelste in goud).
    final fastP = ex.fastest?.paceSecPerKm, slowP = ex.slowest?.paceSecPerKm;
    final rel = fastP == null || slowP == null || slowP - fastP < 1 ? 0.6 : ((slowP - sp.paceSecPerKm) / (slowP - fastP)).clamp(0.0, 1.0);
    return Stack(children: [
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.only(left: 36, top: 2, bottom: 2),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: (0.3 + 0.7 * rel).toDouble()),
              duration: Duration(milliseconds: 700 + 40 * sp.index.clamp(0, 15)),
              curve: Curves.easeOutCubic,
              builder: (_, w, _) => FractionallySizedBox(
                widthFactor: w,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(RwRadius.s),
                    gradient: LinearGradient(
                      colors: isFast
                          ? [const Color(0x00FFFFFF), const Color(0x40FFFFFF)]
                          : [tint.withValues(alpha: 0), tint.withValues(alpha: 0.16)],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              sp.partial ? (sp.meters / 1000).toStringAsFixed(2).replaceAll('.', ',') : '${sp.index}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Row(children: [
              if (_every != 1000) Text('${Fmt.duration(sp.seconds)}  ', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(Fmt.pace(sp.paceSecPerKm).replaceAll(' /km', ''),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: isFast ? (RwColors.isDark ? const Color(0xFFFFFFFF) : const Color(0xFFADADA8)) : (isSlow ? RwColors.warning : RwColors.text),
                  )),
              if (isFast)
                Text('  snelst', style: TextStyle(color: RwColors.isDark ? const Color(0xFFFFFFFF) : const Color(0xFFADADA8), fontSize: 13, fontWeight: FontWeight.w700))
              else if (diff != null && diff.abs() > 3)
                Text('  ${diff < 0 ? '−' : '+'}${diff.abs() ~/ 60}:${(diff.abs() % 60).toString().padLeft(2, '0')}',
                    style: TextStyle(color: diff < 0 ? RwColors.good : RwColors.warning, fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
          if (hasCad)
            SizedBox(
              width: 52,
              child: Text(sp.cadence == null ? '–' : '${sp.cadence!.round()}',
                  textAlign: TextAlign.right, style: TextStyle(color: RwColors.muted)),
            ),
          if (hasHr)
            SizedBox(
              width: 52,
              child: Text(sp.heartRate == null ? '–' : '${sp.heartRate!.round()}',
                  textAlign: TextAlign.right, style: TextStyle(color: RwColors.muted)),
            ),
          if (hasEle)
            SizedBox(
              width: 52,
              child: Text(sp.elevationGain == null ? '–' : '${sp.elevationGain!.round()} m',
                  textAlign: TextAlign.right, style: TextStyle(color: RwColors.muted)),
            ),
          if (hasWind)
          SizedBox(
            width: 72,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (cls != null && cls != WindClass.calm)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(color: windColor(cls), shape: BoxShape.circle),
                  ),
                Text(windText, style: TextStyle(color: RwColors.muted)),
              ],
            ),
          ),
        ],
      ),
    ),
    ]);
  }
}

/// Kleuren van de tempokaart: blauw (rustig) → goud → rood (snel).
const runSlowColor = Color(0xFF4A90D9), runFastColor = Color(0xFFE0533D);

/// Routelijn in stukjes van 100 m, gekleurd op tempo (of hartslag), zoals Strava en Garmin.
List<({List<LatLng> points, Color color})> coloredRunSegments(RunStreams s, {bool heartRate = false}) {
  final segs = valueSegments(s, heartRate: heartRate);
  if (segs.isEmpty) return const [];
  final scale = relativeScale([for (final x in segs) x.value]);
  Color colorOf(double v) {
    final r = scale(v);
    // Tempo: lager = sneller = rood. Hartslag: hoger = rood.
    final t = heartRate ? r : 1 - r;
    return t < 0.5 ? Color.lerp(runSlowColor, RwColors.accent, t * 2)! : Color.lerp(RwColors.accent, runFastColor, (t - 0.5) * 2)!;
  }

  return [for (final x in segs) (points: x.points, color: colorOf(x.value))];
}

/// Kleine legenda "rustig → snel" voor over een kaart.
class PaceLegend extends StatelessWidget {
  const PaceLegend({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: RwColors.background.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(RwRadius.s)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 56,
            height: 5,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(RwRadius.s),
              gradient: const LinearGradient(colors: [runSlowColor, Color(0xFFFFFFFF), runFastColor]),
            ),
          ),
          const SizedBox(width: 7),
          Text(tr('rustig → snel'), style: TextStyle(color: RwColors.muted, fontSize: 13)),
        ]),
      );
}
