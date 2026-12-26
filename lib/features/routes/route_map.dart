import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/disk_image_cache.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../domain/map_tiles.dart';
import '../../domain/geo.dart';
import '../../domain/poi.dart';
import '../../domain/route_geometry.dart';
import 'run_paths_layer.dart';
import 'package:runwise/core/error_reporter.dart';
import 'package:runwise/core/motion.dart';

/// Ondergrond van de kaart.
enum MapLayer { kaart, satelliet }

/// Gekozen ondergrond, gedeeld door alle kaarten en onthouden op het toestel.
final mapLayerNotifier = _MapLayerNotifier();

class _MapLayerNotifier extends ValueNotifier<MapLayer> {
  _MapLayerNotifier() : super(MapLayer.kaart) {
    _load();
  }

  static const _key = 'map_layer';

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (p.getString(_key) == 'satelliet') value = MapLayer.satelliet;
    } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'route_map.dart'); }
  }

  void choose(MapLayer layer) {
    value = layer;
    SharedPreferences.getInstance().then((p) => p.setString(_key, layer.name)).ignore();
  }
}

/// Gratis Nederlandse kaarten van PDOK (Kadaster), zonder sleutel.
/// Buiten Nederland blijft de ondergrond leeg; de route wordt wel getekend.
const _greyTiles = pdokGreyTiles;
const _photoTiles = 'https://service.pdok.nl/hwh/luchtfotorgb/wmts/v1_0/Actueel_orthoHR/EPSG:3857/{z}/{x}/{y}.jpeg';

/// Maakt van de lichtgrijze kaart een donkere kaart in Kadans-stijl:
/// omkeren, dimmen en diep blauwgrijs (9-11), zodat de gouden looppaden en de route oplichten.
const _darkMap = ColorFilter.matrix(<double>[
  -0.56, 0, 0, 0, 150, //
  0, -0.56, 0, 0, 158, //
  0, 0, -0.56, 0, 174, //
  0, 0, 0, 1, 0,
]);

/// Overdag (Zand): de grijze kaart een tikje warm, zodat hij bij het zand past.
const _sandMap = ColorFilter.matrix(<double>[
  0.94, 0, 0, 0, 10, //
  0, 0.91, 0, 0, 9, //
  0, 0, 0.84, 0, 8, //
  0, 0, 0, 1, 0,
]);

/// Kaartkleur bij de huidige weergave.
ColorFilter mapFilter({bool photo = false}) => photo ? _dimPhoto : (RwColors.isDark ? _darkMap : _sandMap);

/// Ondergrond terwijl de kaart laadt.
Color get mapBackground => RwColors.isDark ? const Color(0xFF161D2A) : const Color(0xFFE4DCCD);

/// Rand om de routelijn, zodat hij loskomt van de kaart.
Color get routeHalo => RwColors.isDark ? Colors.black.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.9);

/// Luchtfoto iets donkerder en minder fel, zodat de route leesbaar blijft.
const _dimPhoto = ColorFilter.matrix(<double>[
  0.74, 0.04, 0.02, 0, 0, //
  0.03, 0.76, 0.03, 0, 0, //
  0.02, 0.04, 0.74, 0, 0, //
  0, 0, 0, 1, 0,
]);

/// Kaarttegels via de schijfcache: eerder bekeken stukken laden direct, ook zonder internet.
class CachedTileProvider extends TileProvider {
  CachedTileProvider();

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      CachedNetImage(getTileUrl(coordinates, options), headers: headers);
}

final _cachedTiles = CachedTileProvider();

/// Alleen voor de schermtests: tegels van schijf in plaats van internet.
@visibleForTesting
TileProvider? debugMapTiles;

TileProvider get _tiles => debugMapTiles ?? _cachedTiles;

Color windColor(WindClass c) => switch (c) {
      WindClass.head => RwColors.danger,
      WindClass.tail => RwColors.good,
      WindClass.side || WindClass.calm => RwColors.accent,
    };

ll.LatLng _ll(LatLng p) => ll.LatLng(p.lat, p.lon);

/// Route op een echte kaart: donkere kaart of luchtfoto, gekleurd op de wind,
/// met looprichting, kilometerbordjes, start en finish.
class RouteMap extends StatefulWidget {
  const RouteMap({
    super.key,
    required this.polyline,
    this.windSpeedKmh,
    this.windFromDegrees,
    this.reversed = false,
    this.compact = false,
    this.interactive = true,
    this.showLayerToggle = true,
    this.showLegend = true,
    this.showMyLocation = false,
    this.onExpand,
    this.highlightFraction,
    this.controller,
    this.overlayPadding = EdgeInsets.zero,
    this.borderRadius = 16,
    this.pois = const [],
    this.animateIn = false,
    this.extraMarkers = const [],
    this.colorSegments,
  });

  final String polyline;

  /// Eigen kleuren per stuk (bijv. tempo of hartslag); vervangt de windkleuren als hij gezet is.
  final List<({List<LatLng> points, Color color})>? colorSegments;

  /// De route tekent zich bij het openen vanzelf over de kaart (na je run).
  final bool animateIn;
  final double? windSpeedKmh;
  final double? windFromDegrees;

  /// Toon de route in omgekeerde looprichting (bijv. als dat vandaag beter is).
  final bool reversed;

  /// Kleine kaart: minder pijltjes, geen kilometerbordjes.
  final bool compact;
  final bool interactive;
  final bool showLayerToggle;
  final bool showLegend;
  final bool showMyLocation;

  /// Als gezet: tikken op de kaart opent hem groot.
  final VoidCallback? onExpand;

  /// Markeert een plek op de route (0 = start, 1 = finish), bijv. vanuit het hoogteprofiel.
  final ValueListenable<double?>? highlightFraction;
  final MapController? controller;

  /// Ruimte rond de knoppen op de kaart (voor statusbalk of terugknop).
  final EdgeInsets overlayPadding;
  final double borderRadius;

  /// Watertappunten en toiletten langs de route.
  final List<RoutePoi> pois;

  /// Eigen punten op de kaart (bijv. markeringen uit een run).
  final List<({LatLng point, Widget child})> extraMarkers;

  @override
  State<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<RouteMap> with SingleTickerProviderStateMixin {
  late RouteTrack _track;
  late List<ll.LatLng> _pts;
  late List<WindSegment> _segments;
  AnimationController? _draw;

  @override
  void initState() {
    super.initState();
    _prepare();
    final reduceMotion = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (widget.animateIn && !reduceMotion && _pts.length >= 2) {
      _draw = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
        ..addListener(() => setState(() {}));
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted) _draw?.forward();
      });
    }
  }

  @override
  void dispose() {
    _draw?.dispose();
    super.dispose();
  }

  List<ll.LatLng> _partial(double t) {
    final n = (t * (_pts.length - 1)).floor() + 1;
    return _pts.sublist(0, n.clamp(1, _pts.length));
  }

  /// 0..1 tijdens het intekenen, null als het klaar is (of er geen animatie is).
  double? get _drawProgress {
    final d = _draw;
    if (d == null || d.isCompleted) return null;
    return Curves.easeInOutCubic.transform(d.value);
  }

  @override
  void didUpdateWidget(covariant RouteMap old) {
    super.didUpdateWidget(old);
    if (old.polyline != widget.polyline ||
        old.reversed != widget.reversed ||
        old.windSpeedKmh != widget.windSpeedKmh ||
        old.windFromDegrees != widget.windFromDegrees) {
      _prepare();
    }
  }

  void _prepare() {
    final raw = decodePolyline(widget.polyline);
    _track = RouteTrack(widget.reversed ? raw.reversed.toList() : raw);
    _pts = [for (final p in _track.points) _ll(p)];
    _segments = windSegments(
      _track,
      windSpeedKmh: widget.windSpeedKmh ?? 0,
      windFromDegrees: widget.windSpeedKmh == null ? null : widget.windFromDegrees,
    );
  }

  bool get _windColored => _segments.any((s) => s.windClass != WindClass.calm);

  @override
  Widget build(BuildContext context) {
    if (!_track.isValid) {
      return Container(
        decoration: BoxDecoration(color: RwColors.surfaceHigh, borderRadius: BorderRadius.circular(widget.borderRadius)),
        alignment: Alignment.center,
        child: Text('Geen route om te tonen', style: TextStyle(color: RwColors.subtle)),
      );
    }
    final km = (_track.length / 1000).toStringAsFixed(1).replaceAll('.', ',');
    final windText = !_windColored
        ? ''
        : ' Rood is tegenwind, groen is wind mee.';
    return Semantics(
      label: 'Kaart van de route, $km kilometer.$windText${widget.onExpand != null ? ' Dubbeltik om de kaart groot te openen.' : ''}',
      button: widget.onExpand != null,
      onTap: widget.onExpand,
      child: ValueListenableBuilder<MapLayer>(
        valueListenable: mapLayerNotifier,
        builder: (context, layer, _) => _buildMap(context, layer),
      ),
    );
  }

  Widget _buildMap(BuildContext context, MapLayer layer) {
    final photo = layer == MapLayer.satelliet;
    final density = markerDensity(_track.length, compact: widget.compact);
    final arrows = arrowPositions(_track, density.arrowSpacing);
    final kms = density.kmEvery == 0 ? const <({LatLng point, int km})>[] : kmPositions(_track, everyKm: density.kmEvery);
    final start = _track.points.first, finish = _track.points.last;
    final separateFinish = distanceMeters(start, finish) > 80;
    final pad = widget.overlayPadding;
    final line = widget.compact ? 4.0 : 5.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: Stack(
        children: [
          FlutterMap(
            mapController: widget.controller,
            options: MapOptions(
              initialCameraFit: CameraFit.coordinates(
                coordinates: _pts,
                padding: EdgeInsets.fromLTRB(32, 32 + pad.top, 32, 40 + pad.bottom),
                maxZoom: 17,
              ),
              backgroundColor: photo ? const Color(0xFF1B1D1A) : mapBackground,
              minZoom: 6,
              maxZoom: 19,
              interactionOptions: InteractionOptions(
                flags: widget.interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
              ),
              onTap: widget.onExpand == null ? null : (_, _) => widget.onExpand!(),
            ),
            children: [
              TileLayer(
                urlTemplate: photo ? _photoTiles : _greyTiles,
                userAgentPackageName: 'nl.runwise.app',
                maxNativeZoom: 19,
                tileProvider: _tiles,
                tileBuilder: (context, tile, _) => ColorFiltered(colorFilter: mapFilter(photo: photo), child: tile),
              ),
              if (_drawProgress case final t?) ...[
                // Intekenen: de route groeit van start naar finish, met een gloeiende kop.
                PolylineLayer(polylines: [
                  if (_partial(t).length >= 2) ...[
                    Polyline(points: _partial(t), strokeWidth: line + 10, color: RwColors.accent.withValues(alpha: 0.22)),
                    Polyline(points: _partial(t), strokeWidth: line + 3.5, color: routeHalo),
                    Polyline(points: _partial(t), strokeWidth: line, color: RwColors.accent),
                  ],
                ]),
                MarkerLayer(markers: [
                  Marker(point: _pts.first, width: 30, height: 30, child: _Pin(icon: Icons.flag, color: RwColors.accent)),
                  Marker(
                    point: _partial(t).last,
                    width: 26,
                    height: 26,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: RwColors.accentLight,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [BoxShadow(color: RwColors.accent.withValues(alpha: 0.8), blurRadius: 14, spreadRadius: 2)],
                      ),
                    ),
                  ),
                ]),
              ] else ...[
              PolylineLayer(
                polylines: [
                  // Gloed onder de route.
                  Polyline(
                    points: _pts,
                    strokeWidth: line + 10,
                    color: (photo ? Colors.white : RwColors.accent).withValues(alpha: photo ? 0.16 : 0.22),
                  ),
                  // Donkere rand, zodat de route op elke ondergrond leesbaar is.
                  Polyline(points: _pts, strokeWidth: line + 3.5, color: routeHalo),
                  if (widget.colorSegments case final cs? when cs.isNotEmpty)
                    for (final c in cs) Polyline(points: [for (final p in c.points) _ll(p)], strokeWidth: line, color: c.color)
                  else
                    for (final s in _segments)
                      Polyline(points: [for (final p in s.points) _ll(p)], strokeWidth: line, color: windColor(s.windClass)),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final a in arrows)
                    Marker(
                      point: _ll(a.point),
                      width: 16,
                      height: 16,
                      child: _Arrow(bearing: a.bearing),
                    ),
                  for (final k in kms)
                    Marker(point: _ll(k.point), width: 24, height: 24, child: _KmBadge(k.km)),
                  for (final p in widget.pois)
                    Marker(point: _ll(p.point), width: 26, height: 26, child: PoiIcon(p.kind)),
                  for (final m in widget.extraMarkers)
                    Marker(point: _ll(m.point), width: 36, height: 36, child: m.child),
                  if (separateFinish)
                    Marker(point: _ll(finish), width: 30, height: 30, child: _Pin(icon: Icons.sports_score, color: RwColors.text)),
                  Marker(
                    point: _ll(start),
                    width: 32,
                    height: 32,
                    child: _Pin(icon: separateFinish ? Icons.flag : Icons.flag_circle_outlined, color: RwColors.accent),
                  ),
                ],
              ),
              ],
              if (widget.highlightFraction != null)
                ValueListenableBuilder<double?>(
                  valueListenable: widget.highlightFraction!,
                  builder: (context, f, _) => f == null
                      ? const SizedBox.shrink()
                      : MarkerLayer(markers: [
                          Marker(point: _ll(_track.at(f * _track.length)), width: 22, height: 22, child: const _HighlightDot()),
                        ]),
                ),
              if (widget.showMyLocation) const _MyLocationLayer(),
            ],
          ),
          if (widget.showLayerToggle)
            Positioned(
              top: 10 + pad.top,
              left: 10 + pad.left,
              child: _LayerToggle(layer: layer, onChanged: mapLayerNotifier.choose),
            ),
          if (widget.windFromDegrees != null && widget.windSpeedKmh != null)
            Positioned(
              top: 10 + pad.top,
              right: 10 + pad.right,
              child: _WindBadge(fromDegrees: widget.windFromDegrees!, speed: widget.windSpeedKmh!, compact: widget.compact),
            ),
          if (widget.showLegend)
            Positioned(
              left: 10 + pad.left,
              bottom: 10 + pad.bottom,
              child: _Legend(windColored: _windColored, compact: widget.compact),
            ),
          if (widget.onExpand != null)
            Positioned(
              right: 10 + pad.right,
              bottom: 24 + pad.bottom,
              child: _RoundButton(icon: Icons.open_in_full, tooltip: 'Kaart groot openen', onTap: widget.onExpand!),
            ),
          Positioned(
            right: 0,
            bottom: pad.bottom,
            child: IgnorePointer(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: Colors.black.withValues(alpha: 0.55),
                child: Text(
                  photo ? 'Luchtfoto © Beeldmateriaal.nl, PDOK' : 'Kaart © Kadaster, PDOK',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Onderdelen op de kaart
// ---------------------------------------------------------------------------

class _Arrow extends StatelessWidget {
  const _Arrow({required this.bearing});
  final double bearing;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: bearing * math.pi / 180,
        child: CustomPaint(painter: _ChevronPainter()),
      );
}

/// Pijlpunt die naar boven (noord) wijst; wordt gedraaid naar de looprichting.
class _ChevronPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.22, h * 0.70)
      ..lineTo(w * 0.5, h * 0.30)
      ..lineTo(w * 0.78, h * 0.70);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _KmBadge extends StatelessWidget {
  const _KmBadge(this.km);
  final int km;

  @override
  Widget build(BuildContext context) => Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: RwColors.background,
          shape: BoxShape.circle,
          border: Border.all(color: RwColors.text, width: 1.5),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
        ),
        child: Text(
          '$km',
          style: TextStyle(
            fontFamily: RwFonts.display, fontFeatures: rwTnum,
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: RwColors.text,
            height: 1,
          ),
        ),
      );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: RwColors.background, width: 2.5),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
        ),
        child: Icon(icon, size: 17, color: RwColors.accentDark),
      );
}

class _HighlightDot extends StatelessWidget {
  const _HighlightDot();

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: RwColors.accent, width: 5),
          boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 6)],
        ),
      );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: RwColors.background.withValues(alpha: 0.88),
          shape: CircleBorder(side: BorderSide(color: RwColors.border)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(padding: const EdgeInsets.all(9), child: Icon(icon, size: 20, color: RwColors.text)),
          ),
        ),
      );
}

class _LayerToggle extends StatelessWidget {
  const _LayerToggle({required this.layer, required this.onChanged});
  final MapLayer layer;
  final ValueChanged<MapLayer> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget chip(MapLayer l, IconData icon, String label) {
      final on = layer == l;
      return Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
 behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(l),
          child: AnimatedContainer(
            duration: RwMotion.fast,
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: on ? RwColors.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: on ? RwColors.accentDark : RwColors.muted),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: on ? RwColors.accentDark : RwColors.text),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: RwColors.background.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: RwColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          chip(MapLayer.kaart, Icons.map_outlined, 'Kaart'),
          chip(MapLayer.satelliet, Icons.satellite_alt_outlined, 'Satelliet'),
        ],
      ),
    );
  }
}

/// Pijl in de richting waar de wind naartoe waait, met de snelheid.
class _WindBadge extends StatelessWidget {
  const _WindBadge({required this.fromDegrees, required this.speed, required this.compact});
  final double fromDegrees;
  final double speed;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 5, 10, 5),
        decoration: BoxDecoration(
          color: RwColors.background.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: RwColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.rotate(
              angle: (fromDegrees + 180) * math.pi / 180,
              child: Icon(Icons.navigation, size: 16, color: RwColors.text),
            ),
            const SizedBox(width: 5),
            Text(
              compact ? '${speed.round()}' : '${speed.round()} km/u ${Fmt.compass(fromDegrees)}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: RwColors.text),
            ),
          ],
        ),
      );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.windColored, required this.compact});
  final bool windColored;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 14, height: 4, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 13, color: RwColors.text, fontWeight: FontWeight.w600)),
          ],
        );

    final items = windColored
        ? [
            item(RwColors.danger, 'tegenwind'),
            item(RwColors.accent, 'zijwind'),
            item(RwColors.good, 'wind mee'),
          ]
        : [item(RwColors.accent, compact ? 'weinig wind' : 'weinig wind: elke richting is goed')];

    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: RwColors.background.withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: RwColors.border),
        ),
        child: Wrap(spacing: 9, children: items),
      ),
    );
  }
}

/// Blauwe stip op je eigen locatie (alleen als je daar toestemming voor gaf).
class _MyLocationLayer extends StatefulWidget {
  const _MyLocationLayer();

  @override
  State<_MyLocationLayer> createState() => _MyLocationLayerState();
}

class _MyLocationLayerState extends State<_MyLocationLayer> {
  StreamSubscription<Position>? _sub;
  Position? _pos;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return;
      final last = await Geolocator.getLastKnownPosition();
      if (mounted && last != null) setState(() => _pos = last);
      _sub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 5),
      ).listen((p) {
        if (mounted) setState(() => _pos = p);
      }, onError: (_) {});
    } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'route_map.dart'); }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = _pos;
    if (p == null) return const SizedBox.shrink();
    final point = ll.LatLng(p.latitude, p.longitude);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (p.accuracy > 0 && p.accuracy < 200)
          CircleLayer(circles: [
            CircleMarker(
              point: point,
              radius: p.accuracy,
              useRadiusInMeter: true,
              color: const Color(0xFF4C8DFF).withValues(alpha: 0.15),
              borderColor: const Color(0xFF4C8DFF).withValues(alpha: 0.4),
              borderStrokeWidth: 1,
            ),
          ]),
        MarkerLayer(markers: [
          Marker(
            point: point,
            width: 20,
            height: 20,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF4C8DFF),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
              ),
            ),
          ),
        ]),
      ],
    );
  }
}

/// Rond icoontje voor een watertappunt of toilet.
class PoiIcon extends StatelessWidget {
  const PoiIcon(this.kind, {super.key, this.size = 26});
  final PoiKind kind;
  final double size;

  static const waterColor = Color(0xFF38BDF8);
  static const toiletColor = Color(0xFFA78BFA);

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: kind == PoiKind.water ? waterColor : toiletColor,
          shape: BoxShape.circle,
          border: Border.all(color: RwColors.background, width: 2),
          boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 4)],
        ),
        child: Icon(
          kind == PoiKind.water ? Icons.water_drop : Icons.wc,
          size: size * 0.55,
          color: RwColors.background,
        ),
      );
}

// ---------------------------------------------------------------------------
// Kaart tijdens het lopen en kaart om zelf een route te tekenen
// ---------------------------------------------------------------------------

Widget _baseTiles(bool photo) => TileLayer(
      urlTemplate: photo ? _photoTiles : _greyTiles,
      userAgentPackageName: 'nl.runwise.app',
      maxNativeZoom: 19,
      tileProvider: _tiles,
      tileBuilder: (context, tile, _) => ColorFiltered(colorFilter: mapFilter(photo: photo), child: tile),
    );

Widget _attribution(bool photo) => Positioned(
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          color: Colors.black.withValues(alpha: 0.55),
          child: Text(
            photo ? 'Luchtfoto © Beeldmateriaal.nl, PDOK' : 'Kaart © Kadaster, PDOK',
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ),
      ),
    );

Widget _dot(Color c, {double size = 20}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 6)],
      ),
    );

/// Je positie tijdens het lopen: een stip met een rustig uitdijende ring (zoals een hartslag).
class _PulseDot extends StatefulWidget {
  const _PulseDot({required this.color});
  final Color color;

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void initState() {
    super.initState();
    if (!WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final t = Curves.easeOut.transform(_c.value);
          return Stack(alignment: Alignment.center, children: [
            Container(
              width: 22 + 38 * t,
              height: 22 + 38 * t,
              decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withValues(alpha: 0.35 * (1 - t))),
            ),
            child!,
          ]);
        },
        child: _dot(widget.color, size: 22),
      );
}

/// Je record op de kaart: een gouden baken met een vlaggetje.
class _GhostRunner extends StatelessWidget {
  const _GhostRunner();

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tr('Je record'),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(colors: [Color(0xFFF6E7C1), Color(0xFFC9A15A), Color(0xFF7A5A2A)], stops: [0, 0.6, 1]),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: const Color(0xFFC9A15A).withValues(alpha: 0.6), blurRadius: 12)],
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.emoji_events, size: 16, color: Color(0xFF3A2A12)),
        ),
      );
}

/// Je gelopen spoor en waar je nu bent; volgt je, tenzij je zelf de kaart verschuift.
class LiveTrackMap extends StatefulWidget {
  const LiveTrackMap({super.key, required this.track, this.position, this.planned = const [], this.ghost});
  final List<LatLng> track;
  final LatLng? position;

  /// Waar je record nu zou zijn: een lopend figuurtje op de kaart.
  final LatLng? ghost;

  /// Route die je volgt (onder je spoor getekend).
  final List<LatLng> planned;

  @override
  State<LiveTrackMap> createState() => _LiveTrackMapState();
}

class _LiveTrackMapState extends State<LiveTrackMap> {
  final _map = MapController();
  bool _follow = true;
  bool _ready = false;

  /// Kaart draait mee: jouw looprichting wijst altijd naar boven (zoals een navigatie-app).
  bool _headingUp = false;
  double _heading = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _headingUp = p.getBool('map_heading_up') ?? false);
    }).catchError((Object _) {});
  }

  /// Looprichting uit de laatste ~25 meter van je spoor (minder schokkerig dan per GPS-punt).
  double? _currentHeading() {
    final t = widget.track;
    if (t.length < 2) return null;
    final last = t.last;
    for (var i = t.length - 2; i >= 0; i--) {
      if (distanceMeters(t[i], last) >= 25) return bearingDegrees(t[i], last);
    }
    return null;
  }

  void _toggleHeadingUp() {
    setState(() => _headingUp = !_headingUp);
    SharedPreferences.getInstance().then((p) => p.setBool('map_heading_up', _headingUp)).ignore();
    if (!_ready) return;
    final pos = widget.position ?? (widget.track.isEmpty ? null : widget.track.last);
    if (pos == null) return;
    _map.moveAndRotate(_ll(pos), _map.camera.zoom, _headingUp ? -_heading : 0);
  }

  @override
  void didUpdateWidget(covariant LiveTrackMap old) {
    super.didUpdateWidget(old);
    final p = widget.position;
    final h = _currentHeading();
    if (h != null) _heading = h;
    // Eerste GPS-positie: meteen inzoomen op je straat (de kaart begon op heel Nederland).
    if (_ready && p != null && old.position == null && widget.track.isEmpty) {
      _map.move(_ll(p), math.max(_map.camera.zoom, 16));
      return;
    }
    if (_ready && _follow && p != null && (old.position == null || distanceMeters(old.position!, p) > 1)) {
      if (_headingUp) {
        _map.moveAndRotate(_ll(p), _map.camera.zoom, -_heading);
      } else {
        _map.move(_ll(p), _map.camera.zoom);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.position ?? (widget.track.isEmpty ? null : widget.track.last);
    final pts = [for (final p in widget.track) _ll(p)];
    return ValueListenableBuilder<MapLayer>(
      valueListenable: mapLayerNotifier,
      builder: (context, layer, _) {
        final photo = layer == MapLayer.satelliet;
        return ClipRRect(
          borderRadius: BorderRadius.circular(RwRadius.m),
          child: Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: pos == null
                      ? (widget.planned.isNotEmpty ? _ll(widget.planned.first) : const ll.LatLng(52.15, 5.4))
                      : _ll(pos),
                  initialZoom: pos == null ? 7 : 16,
                  backgroundColor: mapBackground,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                  onMapReady: () => _ready = true,
                  onPositionChanged: (_, hasGesture) {
                    if (hasGesture && _follow) setState(() => _follow = false);
                  },
                ),
                children: [
                  _baseTiles(photo),
                  RunPathsLayer(center: pos ?? (widget.planned.isEmpty ? null : widget.planned.first)),
                  if (widget.planned.length >= 2)
                    PolylineLayer(polylines: [
                      Polyline(points: [for (final p in widget.planned) _ll(p)], strokeWidth: 8, color: Colors.white.withValues(alpha: 0.35)),
                    ]),
                  if (pts.length >= 2)
                    PolylineLayer(polylines: [
                      Polyline(points: pts, strokeWidth: 9, color: routeHalo),
                      Polyline(points: pts, strokeWidth: 5.5, color: RwColors.accent),
                    ]),
                  MarkerLayer(markers: [
                    if (pts.isNotEmpty) Marker(point: pts.first, width: 28, height: 28, child: _Pin(icon: Icons.flag, color: RwColors.accent)),
                    if (widget.ghost != null)
                      Marker(point: _ll(widget.ghost!), width: 30, height: 30, rotate: true, child: const _GhostRunner()),
                    if (pos != null && !_headingUp) Marker(point: _ll(pos), width: 60, height: 60, child: const _PulseDot(color: Color(0xFF4C8DFF))),
                    if (pos != null && _headingUp)
                      Marker(
                        point: _ll(pos),
                        width: 34,
                        height: 34,
                        // Rechtop houden t.o.v. het scherm: de kaart draait al mee, dus omhoog = jouw looprichting.
                        rotate: true,
                        child: const Icon(Icons.navigation, color: Color(0xFF4C8DFF), size: 30, shadows: [Shadow(blurRadius: 6)]),
                      ),
                  ]),
                ],
              ),
              Positioned(top: 10, left: 10, child: _LayerToggle(layer: layer, onChanged: mapLayerNotifier.choose)),
              // Knoppen in één kolom rechts (zoals in andere loop-apps): richting, looppaden.
              Positioned(
                top: 10,
                right: 10,
                child: Column(children: [
                  _RoundButton(
                    icon: _headingUp ? Icons.explore : Icons.explore_outlined,
                    tooltip: _headingUp ? 'Noorden boven' : 'Looprichting boven (kaart draait mee)',
                    onTap: _toggleHeadingUp,
                  ),
                  const SizedBox(height: 8),
                  const RunPathsButton(),
                ]),
              ),
              if (!_follow && pos != null)
                Positioned(
                  right: 10,
                  bottom: 24,
                  child: _RoundButton(
                    icon: Icons.my_location,
                    tooltip: 'Volg mij weer',
                    onTap: () {
                      setState(() => _follow = true);
                      _map.move(_ll(pos), math.max(_map.camera.zoom, 15));
                    },
                  ),
                ),
              _attribution(photo),
            ],
          ),
        );
      },
    );
  }
}

/// Kaart om een route te tekenen: tik punten, de route volgt paden en wegen.
class DrawRouteMap extends StatelessWidget {
  const DrawRouteMap({
    super.key,
    required this.controller,
    required this.center,
    required this.taps,
    required this.routed,
    required this.onTap,
    this.onMoveTap,
  });

  final MapController controller;
  final LatLng center;
  final List<LatLng> taps;

  /// De gevolgde route (leeg zolang er nog niets is berekend).
  final List<LatLng> routed;
  final ValueChanged<LatLng> onTap;

  /// Lang drukken op een punt: verwijderen.
  final ValueChanged<int>? onMoveTap;

  @override
  Widget build(BuildContext context) {
    final line = [for (final p in routed) _ll(p)];
    final straight = [for (final p in taps) _ll(p)];
    return ValueListenableBuilder<MapLayer>(
      valueListenable: mapLayerNotifier,
      builder: (context, layer, _) {
        final photo = layer == MapLayer.satelliet;
        return Stack(
          children: [
            FlutterMap(
              mapController: controller,
              options: MapOptions(
                initialCenter: _ll(center),
                initialZoom: 15,
                minZoom: 6,
                maxZoom: 19,
                backgroundColor: mapBackground,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
                onTap: (_, p) => onTap(LatLng(p.latitude, p.longitude)),
              ),
              children: [
                _baseTiles(photo),
                RunPathsLayer(center: center),
                PolylineLayer(polylines: [
                  if (line.length < 2 && straight.length >= 2)
                    Polyline(
                      points: straight,
                      strokeWidth: 3,
                      color: RwColors.accent.withValues(alpha: 0.6),
                      pattern: StrokePattern.dashed(segments: const [10, 8]),
                    ),
                  if (line.length >= 2) ...[
                    Polyline(points: line, strokeWidth: 9, color: routeHalo),
                    Polyline(points: line, strokeWidth: 5.5, color: RwColors.accent),
                  ],
                ]),
                MarkerLayer(markers: [
                  for (final (i, p) in taps.indexed)
                    Marker(
                      point: _ll(p),
                      width: i == 0 ? 30 : 22,
                      height: i == 0 ? 30 : 22,
                      child: GestureDetector(
                        onLongPress: onMoveTap == null ? null : () => onMoveTap!(i),
                        child: i == 0
                            ? _Pin(icon: Icons.flag, color: RwColors.accent)
                            : Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: RwColors.background,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: RwColors.accent, width: 3),
                                ),
                                child: Text('$i', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                      ),
                    ),
                ]),
                const _MyLocationLayer(),
              ],
            ),
            Positioned(top: 10, right: 10, child: _LayerToggle(layer: layer, onChanged: mapLayerNotifier.choose)),
            const Positioned(top: 54, right: 10, child: RunPathsButton()),
            _attribution(photo),
          ],
        );
      },
    );
  }
}

/// Voor andere kaarten in de app: dezelfde ondergrond (donker of luchtfoto) en wissel-knop.
Widget baseTileLayer(bool photo) => _baseTiles(photo);
Widget mapAttribution(bool photo) => _attribution(photo);
Widget mapLayerToggle(MapLayer layer) => _LayerToggle(layer: layer, onChanged: mapLayerNotifier.choose);
