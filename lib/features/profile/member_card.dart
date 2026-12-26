import 'package:flutter/material.dart';

import '../../core/i18n.dart';
import '../../shared/film.dart';

/// Jij als loper: foto, je naam groot, en in één zin wat je al liep.
class MemberCard extends StatelessWidget {
  const MemberCard({
    super.key,
    required this.name,
    required this.runs,
    required this.km,
    required this.badges,
    required this.since,
    required this.premium,
    this.onBadges,
    this.top,
    this.height = 300,
  });
  final String name;
  final int runs;
  final double km;
  final int badges;
  final DateTime? since;
  final bool premium;
  final VoidCallback? onBadges;
  final Widget? top;
  final double height;

  static const _months = ['januari', 'februari', 'maart', 'april', 'mei', 'juni', 'juli', 'augustus', 'september', 'oktober', 'november', 'december'];

  @override
  Widget build(BuildContext context) {
    final total = km.round().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    final sub = runs == 0
        ? tr('Je eerste run komt hier te staan.')
        : since == null
            ? trf('{km} km in {n} runs', {'km': total, 'n': '$runs'})
            : trf('{km} km in {n} runs, sinds {maand}', {'km': total, 'n': '$runs', 'maand': '${tr(_months[since!.month - 1])} ${since!.year}'});
    return FilmHero(
      film: Film.donker,
      height: height,
      size: 72,
      title: name.isEmpty ? tr('Loper') : name.split(' ').first,
      sub: premium ? '$sub. Premium.' : '$sub.',
      top: top,
      child: onBadges == null || badges == 0
          ? null
          : TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onBadges,
              child: Text(trf('{n} badges bekijken', {'n': '$badges'})),
            ),
    );
  }
}
