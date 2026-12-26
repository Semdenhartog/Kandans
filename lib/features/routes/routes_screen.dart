import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/supabase.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/sync_service.dart';
import '../../domain/gpx_parser.dart';
import '../../domain/route_filter.dart';
import '../../shared/film.dart';
import '../../shared/first_tips.dart';
import '../../shared/widgets.dart';
import '../dashboard/dashboard_providers.dart';
import 'route_undo.dart';
import 'routes_film.dart';
import 'routes_overview_map.dart';
import 'strava_routes_screen.dart';
import '../../shared/nav_buttons.dart';

class RoutesScreen extends ConsumerStatefulWidget {
  const RoutesScreen({super.key});

  @override
  ConsumerState<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends ConsumerState<RoutesScreen> {
  /// Moment dat de lijst verscheen (voor de instap-animatie).
  final _since = DateTime.now();
  bool _importing = false;
  bool _mapView = false;

  // Zoeken en filteren (alleen zichtbaar vanaf 4 routes).
  String _query = '';
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    hiddenRoutes.addListener(_onHidden);
  }

  void _onHidden() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    hiddenRoutes.removeListener(_onHidden);
    _search.dispose();
    super.dispose();
  }
  bool _favOnly = false;
  RouteLength _length = RouteLength.all;
  RouteSort _sort = RouteSort.recent;

  Widget _filters(int total, int shown) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            hintText: tr('Zoek een route'),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Wissen',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _query = '';
                      _search.clear();
                    }),
                  ),
            isDense: true,
          ),
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                avatar: Icon(Icons.star_outline, size: 18, color: _favOnly ? RwColors.accentDark : null),
                label: Text(tr('Favorieten')),
                selected: _favOnly,
                onSelected: (v) => setState(() => _favOnly = v),
              ),
              const SizedBox(width: 8),
              for (final l in RouteLength.values.skip(1)) ...[
                ChoiceChip(
                  label: Text(l.label),
                  selected: _length == l,
                  onSelected: (v) => setState(() => _length = v ? l : RouteLength.all),
                ),
                const SizedBox(width: 8),
              ],
              PopupMenuButton<RouteSort>(
                tooltip: 'Sorteren',
                initialValue: _sort,
                onSelected: (v) => setState(() => _sort = v),
                itemBuilder: (_) => [for (final o in RouteSort.values) PopupMenuItem(value: o, child: Text(o.label))],
                child: Chip(avatar: const Icon(Icons.sort, size: 18), label: Text(_sort.label)),
              ),
            ],
          ),
        ),
        if (shown != total)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('$shown van $total routes', style: TextStyle(color: RwColors.subtle, fontSize: 13)),
          ),
      ],
    );
  }

  /// Gemiddeld tempo van recente runs, voor de geschatte duur van een route.
  double _typicalPace() {
    final runs = ref.read(activitiesProvider).when(
          data: (a) => a,
          loading: () => const <Activity>[],
          error: (_, _) => const <Activity>[],
        );
    final recent = runs.take(10).where((a) => a.paceSecondsPerKm > 0).toList();
    if (recent.isEmpty) return 360;
    return recent.fold<double>(0, (s, a) => s + a.paceSecondsPerKm) / recent.length;
  }

  Future<void> _importGpx() async {
    setState(() => _importing = true);
    try {
      final file = await FilePicker.pickFile(type: FileType.any);
      if (file == null) return;
      if (!file.name.toLowerCase().endsWith('.gpx')) {
        throw GpxParseException('Kies een .gpx-bestand.');
      }
      final bytes = await file.readAsBytes();
      final route = parseGpx(
        utf8.decode(bytes, allowMalformed: true),
        fallbackName: file.name.replaceAll(RegExp(r'\.gpx$', caseSensitive: false), ''),
        estimatedPaceSecPerKm: _typicalPace(),
      );
      final id = await ref.read(repositoryProvider).addRoute(route);
      ref.invalidate(routesProvider);
      final linked = await ref.read(syncServiceProvider).autoLinkRuns().catchError((_) => 0);
      if (!mounted) return;
      showMessage(
        context,
        'Route "${route.name}" toegevoegd (${Fmt.km(route.distanceMeters, decimals: 1)}).'
        '${linked > 0 ? ' $linked eerdere ${linked == 1 ? 'run' : 'runs'} op deze route gekoppeld.' : ''}',
      );
      context.go('/routes/$id?nieuw=1');
    } on GpxParseException catch (e) {
      if (mounted) showMessage(context, e.message, error: true);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(routesProvider);
    final bests = ref.watch(routeBestProvider).value ?? const {};
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(tr('Routes')),
        actions: [
          IconButton(
            tooltip: _mapView ? tr('Toon als lijst') : tr('Toon op de kaart'),
            onPressed: () => setState(() => _mapView = !_mapView),
            icon: Icon(_mapView ? Icons.view_list_outlined : Icons.map_outlined),
          ),
          IconButton(
            tooltip: tr('GPX importeren'),
            onPressed: _importing ? null : _importGpx,
            icon: _importing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.upload_file),
          ),
          // Alleen als Strava gekoppeld is: je Strava-routes importeren.
          if (ref.watch(stravaConnectionProvider).value != null)
            IconButton(
              tooltip: tr('Routes uit Strava'),
              onPressed: () => openStravaRoutes(context),
              icon: const Icon(Icons.cloud_download_outlined),
            ),
          const MeButton(),
        ],
      ),
      body: Column(children: [
        const FirstTip(id: 'routes', icon: Icons.route, text: 'Maak of teken een route en zet hem met één knop op je horloge. Bij het lopen mag je overal instappen: Kadans wijst de weg.'),
        Expanded(child: routes.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: friendlyError(e),
          onRetry: () => ref.invalidate(routesProvider),
        ),
        data: (all) {
          final hidden = hiddenRoutes.value;
          final list = hidden.isEmpty ? all : all.where((r) => !hidden.contains(r.id)).toList();
          if (list.isEmpty) {
            return const RoutesEmpty();
          }
          if (_mapView) return RoutesOverviewMap(routes: list, bests: bests);
          final withFilters = list.length >= 4;
          final shown = withFilters
              ? filterRoutes<RunRoute>(list,
                  name: (r) => r.name,
                  meters: (r) => r.distanceMeters,
                  favorite: (r) => r.isFavorite,
                  query: _query,
                  favoritesOnly: _favOnly,
                  length: _length,
                  sort: _sort)
              : list;
          // Zonder zoekopdracht: de bovenste route groot op de kaart, de rest als lijst.
          final filtering = _query.isNotEmpty || _favOnly || _length != RouteLength.all;
          final feature = filtering || shown.isEmpty ? null : shown.firstWhere((r) => r.isFavorite, orElse: () => shown.first);
          final rows = [for (final r in shown) if (r != feature) r];
          final before = <Widget>[
            if (feature != null) RouteFeature(route: feature, best: bests[feature.id]?.start),
            const RouteMakeButtons(),
            if (withFilters) Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 6), child: _filters(list.length, shown.length)),
          ];
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(routesProvider);
              await ref.read(routesProvider.future).catchError((Object _) => const <RunRoute>[]);
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: before.length + rows.length + 1,
              itemBuilder: (context, index) {
                if (index < before.length) return before[index];
                final i = index - before.length;
                final Widget child;
                if (i < rows.length) {
                  child = StaggerIn(index: i, since: _since, child: RouteRow(route: rows[i], best: bests[rows[i].id]?.start));
                } else if (shown.isEmpty) {
                  child = Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(tr('Geen routes gevonden. Pas je zoekopdracht of filter aan.'), style: TextStyle(color: RwColors.muted, fontSize: 17)),
                  );
                } else {
                  child = FilmRow(title: tr('Je rondje aan de muur'), sub: tr('Laat een route drukken als poster'), onTap: () => context.push('/shop'));
                }
                return Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child);
              },
            ),
          );
        },
      )),
      ]),
    );
  }
}
