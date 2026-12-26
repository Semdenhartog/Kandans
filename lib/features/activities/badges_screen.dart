import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/kadans_effect_store.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';
import '../../domain/badges.dart' as bd;
import '../../shared/film.dart';
import '../../shared/widgets.dart';
import '../challenges/challenges.dart' show challengeMedalsProvider, ChallengeMedal;
import '../../data/services/run_pause_store.dart';

void openBadges(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BadgesScreen()));
}

IconData badgeIcon(String name) => switch (name) {
      'flag' => Icons.flag,
      'verified' => Icons.verified_outlined,
      'looks_5' => Icons.looks_5,
      'filter_9_plus' => Icons.filter_9_plus,
      'military_tech' => Icons.military_tech,
      'emoji_events' => Icons.emoji_events,
      'directions_run' => Icons.directions_run,
      'route' => Icons.route,
      'public' => Icons.public,
      'local_fire_department' => Icons.local_fire_department,
      'wb_twilight' => Icons.wb_twilight,
      'nightlight' => Icons.nightlight,
      'terrain' => Icons.terrain,
      'explore' => Icons.explore,
      'air' => Icons.air,
      'storm' => Icons.storm,
      'ac_unit' => Icons.ac_unit,
      'water_drop' => Icons.water_drop,
      'bolt' => Icons.bolt,
      'wb_sunny' => Icons.wb_sunny,
      'light_mode' => Icons.light_mode,
      'park' => Icons.park,
      'celebration' => Icons.celebration,
      'eco' => Icons.eco,
      'event_repeat' => Icons.event_repeat,
      'calendar_month' => Icons.calendar_month,
      'cake' => Icons.cake,
      'map' => Icons.map,
      'travel_explore' => Icons.travel_explore,
      'luggage' => Icons.luggage,
      'landscape' => Icons.landscape,
      _ => Icons.star,
    };

/// Badges en mijlpalen (zoals de awards in Nike Run Club), met eigen Kadans-weerbadges.
class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final runs = ref.watch(activitiesProvider).value ?? const <Activity>[];
    final all = bd.computeBadges(runs,
        pausedWeeks: ref.watch(pausedWeeksProvider), wellChosen: ref.watch(kadansEffectProvider).value?.wellChosenIds ?? const {});
    final earned = [for (final b in all) if (b.earned) b]..sort((a, b) => b.earnedAt!.compareTo(a.earnedAt!));
    // Wat het dichtst bij is, bovenaan. Zonder voortgang valt er nog niets te laten zien.
    final next = [for (final b in all) if (!b.earned && b.progress > 0) b]..sort((a, b) => b.progress.compareTo(a.progress));
    return Scaffold(
      appBar: AppBar(title: Text(tr('Badges')), actions: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: Center(child: Text(trf('{n} van {totaal}', {'n': earned.length, 'totaal': all.length}), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
        ),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(earned.isEmpty ? tr('Je eerste badge komt na je eerste run.') : tr('Wat je al deed.'), style: RwText.big(44)),
          const SizedBox(height: 10),
          for (final b in earned.take(4))
            FilmRow(
              leading: _Medal(badge: b, size: 44),
              title: b.title,
              sub: Fmt.dateLong(b.earnedAt!),
              onTap: () => showBadge(context, b),
            ),
          if (next.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text(tr('Hierna'), style: RwText.overline),
            for (final b in next.take(3)) _NextRow(badge: b),
          ],
          // Medailles van gehaalde uitdagingen.
          if (ref.watch(challengeMedalsProvider) case final medals when medals.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(calmCase('UITDAGINGEN'), style: RwText.overline),
            const SizedBox(height: 10),
            Wrap(spacing: 12, runSpacing: 12, children: [for (final m in medals) ChallengeMedal(progress: m)]),
          ],
          for (final cat in bd.BadgeCategory.values) ...[
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Text(calmCase(cat.title), style: RwText.overline)),
              Text(
                '${all.where((b) => b.category == cat && b.earned).length}/${all.where((b) => b.category == cat).length}',
                style: TextStyle(color: RwColors.subtle, fontSize: 13),
              ),
            ]),
            if (cat.subtitle != null) ...[
              const SizedBox(height: 4),
              Text(cat.subtitle!, style: TextStyle(color: RwColors.subtle, fontSize: 13)),
            ],
            const SizedBox(height: 10),
            _Grid(badges: [for (final b in all) if (b.category == cat) b]),
          ],
        ],
      ),
    );
  }
}

/// Bijna verdiend: naam, een dunne lijn die volloopt en hoe ver je bent.
class _NextRow extends StatelessWidget {
  const _NextRow({required this.badge});
  final bd.Badge badge;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () => showBadge(context, badge),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: RwColors.border))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(badge.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                LinearProgressIndicator(value: badge.progress, minHeight: 3, color: RwColors.text, backgroundColor: RwColors.bar),
              ]),
            ),
            const SizedBox(width: 18),
            Text('${(badge.progress * 100).round()}%', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.6)),
          ]),
        ),
      );
}

/// Uitleg bij één badge, van onderen in beeld.
void showBadge(BuildContext context, bd.Badge b) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(alignment: Alignment.centerLeft, child: _Medal(badge: b, size: 112)),
            const SizedBox(height: 18),
            Text(b.title, style: RwText.big(36)),
            const SizedBox(height: 8),
            Text(b.description, style: TextStyle(color: RwColors.muted, fontSize: 17, height: 1.4)),
            const SizedBox(height: 14),
            Text(
              '${b.tier.label}, ${b.earned ? 'verdiend op ${Fmt.dateLong(b.earnedAt!)}' : (b.progress > 0 ? '${(b.progress * 100).round()}% op weg' : 'nog niet verdiend')}',
              style: TextStyle(color: b.earned ? RwColors.text : RwColors.subtle, fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ]),
        ),
      ),
    );

class _Grid extends StatelessWidget {
  const _Grid({required this.badges});
  final List<bd.Badge> badges;

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
        children: [for (final b in badges) BadgeTile(badge: b)],
      );
}

class BadgeTile extends StatelessWidget {
  const BadgeTile({super.key, required this.badge, this.size = 64});
  final bd.Badge badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final b = badge;
    return InkWell(
      onTap: () => showBadge(context, b),
      child: Column(
        children: [
          _Medal(badge: b, size: size),
          const SizedBox(height: 6),
          Text(b.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: b.earned ? RwColors.text : RwColors.subtle)),
        ],
      ),
    );
  }
}

/// Effen schijf: wit als je hem hebt, donker als hij nog komt. De ring eromheen toont hoe ver je bent.
class _Medal extends StatelessWidget {
  const _Medal({required this.badge, required this.size});
  final bd.Badge badge;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, fit: StackFit.expand, children: [
          if (!badge.earned && badge.progress > 0)
            CircularProgressIndicator(value: badge.progress, strokeWidth: 3, color: RwColors.text, backgroundColor: RwColors.bar),
          Padding(
            padding: EdgeInsets.all(badge.earned ? 0 : 5),
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: badge.earned ? RwColors.button : RwColors.surface),
              child: Icon(badgeIcon(badge.icon), size: size * 0.44, color: badge.earned ? RwColors.accentDark : RwColors.subtle),
            ),
          ),
        ]),
      );
}

/// Banner op het overzicht na je run: nieuw verdiende badges.
class NewBadgesBanner extends StatelessWidget {
  const NewBadgesBanner({super.key, required this.badges});
  final List<bd.Badge> badges;

  @override
  Widget build(BuildContext context) => RwCard(
        title: badges.length == 1 ? 'NIEUWE BADGE' : '${badges.length} NIEUWE BADGES',
        child: SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: badges.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SizedBox(width: 80, child: BadgeTile(badge: badges[i], size: 56)),
          ),
        ),
      );
}
