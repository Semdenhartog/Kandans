import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n.dart';
import '../../data/repositories/repositories.dart';
import '../../shared/film.dart';
import '../../shared/widgets.dart';
import '../challenges/goals_screen.dart';
import '../profile/pain_screen.dart' show openPainScreen;
import '../profile/strava_archive_screen.dart';
import 'badges_screen.dart' show openBadges;
import 'fitness_screen.dart';
import 'photo_wall_screen.dart';
import 'run_insights_screens.dart';
import 'segments_screen.dart' show openSegments;
import 'strength_screen.dart' show openStrength;
import 'year_story_screen.dart';

void openRunsHub(BuildContext context, {required VoidCallback onImport, required ValueChanged<bool> onExport}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RunsHubScreen(onImport: onImport, onExport: onExport)));

/// Alles over je runs: één lijst met alles wat je met je runs kunt.
class RunsHubScreen extends ConsumerWidget {
  const RunsHubScreen({super.key, required this.onImport, required this.onExport});
  final VoidCallback onImport;

  /// true = GPS-sporen (GPX), false = tabel (CSV).
  final ValueChanged<bool> onExport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(activitiesProvider).value?.length ?? 0;
    final now = DateTime.now();
    void go(String path) {
      Navigator.of(context).pop();
      context.go(path);
    }

    Widget head(String text) => Padding(padding: const EdgeInsets.only(top: 26, bottom: 2), child: SectionLabel(text, number: 1));
    return Scaffold(
      appBar: AppBar(title: Text(tr('Alles over je runs'))),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), children: [
        if (n >= 5) FilmRow(title: tr('Records'), onTap: () => go('/runs/records')),
        if (n >= 5) FilmRow(title: tr('Fitheid en vorm'), onTap: () => openFitness(context)),
        FilmRow(title: tr('Doelen'), onTap: () => openGoals(context)),
        FilmRow(title: tr('Badges'), onTap: () => openBadges(context)),
        FilmRow(title: tr('Kalender'), onTap: () => openCalendar(context)),
        if (n >= 20) FilmRow(title: tr('Jaaroverzicht'), onTap: () => openYearStory(context, year: now.month == 1 ? now.year - 1 : now.year)),
        FilmRow(title: tr('Mijn stukken'), onTap: () => openSegments(context)),
        if (n >= 20) FilmRow(title: tr('Overal gelopen'), onTap: () => openHeatmap(context)),
        FilmRow(title: tr('Fotomuur'), onTap: () => openPhotoWall(context)),
        head(tr('Lichaam en spullen')),
        FilmRow(title: tr('Pijntjes'), onTap: () => openPainScreen(context)),
        FilmRow(title: tr('Kracht en rekken'), onTap: () => openStrength(context)),
        FilmRow(title: tr('Schoenen'), onTap: () => go('/me/shoes')),
        head(tr('Runs toevoegen en meenemen')),
        FilmRow(title: tr('Run importeren'), sub: tr('GPX-, TCX- of FIT-bestand'), onTap: onImport),
        FilmRow(title: tr('Strava-archief ophalen'), onTap: () => openStravaArchive(context)),
        FilmRow(title: tr('Runs exporteren'), sub: tr('Als tabel (CSV)'), onTap: () => onExport(false)),
        FilmRow(title: tr('GPS-sporen exporteren'), sub: tr('Als GPX-bestand'), onTap: () => onExport(true)),
      ]),
    );
  }
}