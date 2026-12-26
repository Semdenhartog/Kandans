import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../shared/film.dart';
import 'route_map.dart';
import 'route_photos_strip.dart';

/// Bovenaan Routes: je eerste route groot op de kaart, met wanneer je hem het best loopt.
class RouteFeature extends StatelessWidget {
  const RouteFeature({super.key, required this.route, this.best});
  final RunRoute route;
  final DateTime? best;

  @override
  Widget build(BuildContext context) {
    void open() => context.go('/routes/${route.id}');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: 250,
        child: RouteMap(
          polyline: route.polyline,
          compact: true,
          interactive: false,
          showLayerToggle: false,
          showLegend: false,
          borderRadius: 0,
          onExpand: open,
        ),
      ),
      InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              Expanded(child: Text(route.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: RwText.big(32))),
              const SizedBox(width: 12),
              Text(Fmt.km(route.distanceMeters, decimals: 1), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.6)),
            ]),
            const SizedBox(height: 6),
            Text(routeSubtitle(route, best), style: TextStyle(fontSize: 16, color: RwColors.subtle)),
          ]),
        ),
      ),
    ]);
  }
}

/// Eén regel onder de naam: het beste moment, of anders hoogte en herkomst.
String routeSubtitle(RunRoute r, DateTime? best) => best != null
    ? trf('Beste moment {tijd}', {'tijd': Fmt.time(best)})
    : [if (r.elevationGainMeters != null) '${r.elevationGainMeters!.round()} m ${tr('hoogte')}', r.sourceLabel].join(', ');

/// Route in de lijst.
class RouteRow extends StatelessWidget {
  const RouteRow({super.key, required this.route, this.best});
  final RunRoute route;
  final DateTime? best;

  @override
  Widget build(BuildContext context) => FilmRow(
        leading: RouteThumb(polyline: route.polyline, size: 56),
        title: route.name,
        sub: routeSubtitle(route, best),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (route.isFavorite) Padding(padding: const EdgeInsets.only(right: 8), child: Icon(Icons.star, size: 16, color: RwColors.subtle)),
          Text(Fmt.km(route.distanceMeters, decimals: 1).replaceAll(' km', ''), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.6)),
        ]),
        onTap: () => context.go('/routes/${route.id}'),
      );
}

/// Een rondje laten maken of zelf tekenen.
class RouteMakeButtons extends StatelessWidget {
  const RouteMakeButtons({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        child: Row(children: [
          Expanded(child: FilledButton(onPressed: () => context.go('/routes/maken'), child: _fit(tr('Maak een rondje')))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: () => context.go('/routes/tekenen'), child: _fit(tr('Teken zelf')))),
        ]),
      );

  Widget _fit(String s) => FittedBox(fit: BoxFit.scaleDown, child: Text(s, maxLines: 1));
}

/// Nog geen routes: de vraag groot over een foto.
class RoutesEmpty extends StatelessWidget {
  const RoutesEmpty({super.key});

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.only(bottom: 100), children: [
        FilmHero(
          film: Film.goud,
          height: 440,
          size: 54,
          title: tr('Waar loop je heen?'),
          sub: tr('Kadans maakt een rondje vanaf huis, met op de terugweg de wind mee.'),
        ),
        const RouteMakeButtons(),
      ]);
}
