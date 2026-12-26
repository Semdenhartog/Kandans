import 'package:flutter/material.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../shared/score_ring.dart';

// Vaste kleuren: deelkaarten zijn altijd donker-goud (huisstijl), los van licht/donker in de app.
const shareSurface = Color(0xFF221C15);
const shareGold = Color(0xFFD9BF92);
const shareGoldLight = Color(0xFFF0DDB6);
const shareGoldDeep = Color(0xFFB8955F);
const shareText = Color(0xFFF4EDE2);
const shareMuted = Color(0xFFB7AA97);

/// Jouw echte moment op de deelkaart. Bewust zonder plaats: je deelt niet waar je loopt.
class ShareMoment {
  const ShareMoment({required this.day, required this.time, required this.temp, required this.wind, required this.score});
  final String day, time, temp, wind;
  final int score;
}

/// Het blok met tijd, weer en score. Zonder [moment] een voorbeeld van wat je in de app ziet.
class ShareMomentBox extends StatelessWidget {
  const ShareMomentBox({super.key, this.moment});
  final ShareMoment? moment;

  TextStyle _display(double size, Color color) =>
      TextStyle(fontFamily: RwFonts.display, fontSize: size, height: 1.05, color: color, fontWeight: FontWeight.w800, fontFeatures: rwTnum);

  @override
  Widget build(BuildContext context) {
    final m = moment;
    const small = TextStyle(fontFamily: RwFonts.body, fontSize: 11, height: 1.35, color: shareText);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: shareSurface,
        borderRadius: BorderRadius.circular(RwRadius.m),
        border: Border.all(color: shareGoldDeep.withValues(alpha: 0.6)),
      ),
      child: Row(children: [
        ScoreRing(score: m?.score ?? 92, size: 62, color: shareGold, textColor: shareGoldLight, track: shareGold.withValues(alpha: 0.18)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m == null ? tr('VANDAAG BESTE MOMENT') : '${m.day} · ${tr('Beste moment')}'.toUpperCase(),
                style: _display(8.5, shareMuted).copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.2)),
            const SizedBox(height: 2),
            Text(m?.time ?? '18:40', style: _display(30, shareGoldLight)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.thermostat, size: 13, color: shareGold),
              const SizedBox(width: 3),
              Text(m?.temp ?? '11°', style: small),
              const SizedBox(width: 10),
              const Icon(Icons.air, size: 13, color: shareGold),
              const SizedBox(width: 3),
              Flexible(child: Text(m?.wind ?? tr('wind mee terug'), style: small)),
            ]),
          ]),
        ),
      ]),
    );
  }
}
