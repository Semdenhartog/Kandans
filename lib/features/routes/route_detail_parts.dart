import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../shared/film.dart';

/// Onder de kaart op het routedetail: de naam groot, met afstand, hoogte en verwachte tijd.
class RouteDetailHead extends StatelessWidget {
  const RouteDetailHead({super.key, required this.route});
  final RunRoute route;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(route.name, style: RwText.big(44), textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2)),
          const SizedBox(height: 16),
          FilmFacts([
            (tr('Afstand').toLowerCase(), Fmt.km(route.distanceMeters, decimals: 1)),
            (tr('hoogte'), route.elevationGainMeters == null ? '–' : '${route.elevationGainMeters!.round()} m'),
            (tr('Verwacht').toLowerCase(), route.estimatedDurationSeconds == null ? '–' : Fmt.duration(route.estimatedDurationSeconds!)),
          ], size: 34),
        ]),
      );
}

/// Vast onderaan: nu lopen, of de route naar je horloge sturen.
class RouteDetailButtons extends StatelessWidget {
  const RouteDetailButtons({super.key, required this.onRun, required this.onWatch});
  final VoidCallback onRun, onWatch;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: RwColors.background,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: Row(children: [
              Expanded(child: FilledButton(onPressed: onRun, child: _fit(tr('Loop deze route')))),
              const SizedBox(width: 10),
              Expanded(child: OutlinedButton(onPressed: onWatch, child: _fit(tr('Naar je horloge')))),
            ]),
          ),
        ),
      );

  Widget _fit(String s) => FittedBox(fit: BoxFit.scaleDown, child: Text(s, maxLines: 1));
}
