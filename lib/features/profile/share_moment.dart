import 'package:flutter/material.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../shared/score_ring.dart';

// Vaste kleuren: deelkaarten zijn altijd donker-goud (huisstijl), los van licht/donker in de app.
const shareSurface = Color(0xFF1A1A19);
const shareGold = Color(0xFFFFFFFF);
const shareGoldLight = Color(0xFFFFFFFF);
const shareGoldDeep = Color(0xFFFFFFFF);
const shareText = Color(0xFFFFFFFF);
const shareMuted = Color(0xFFFFFFFF);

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

  @override
  Widget build(BuildContext context) {
    final m = moment;
    final time = m?.time ?? '18:40';
    final p = time.split(':');
    final hour = (int.tryParse(p.first) ?? 18) + (int.tryParse(p.last) ?? 0) / 60;
    const small = TextStyle(fontFamily: RwFonts.body, fontSize: 13, fontWeight: FontWeight.w600, color: shareText);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MiniArc(time: time, hour: hour, score: m?.score ?? 92, height: 158),
      const SizedBox(height: 6),
      Text('${m?.day ?? tr('Vandaag')} · ${m?.temp ?? '11°'} · ${m?.wind ?? tr('wind mee terug')}', textAlign: TextAlign.center, style: small),
    ]);
  }
}
