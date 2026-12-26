import 'package:flutter/material.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';

/// Laat zien wat je krijgt in plaats van het te beschrijven: één vraag en één antwoord, duidelijk als voorbeeld.
class PremiumExample extends StatelessWidget {
  const PremiumExample({super.key});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr('Voorbeeld'), style: RwText.label),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            margin: const EdgeInsets.only(left: 56),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: RwColors.surface, borderRadius: BorderRadius.circular(RwRadius.s)),
            child: Text(tr('Morgen is het 3 graden en nat. Wat trek ik aan?'), style: const TextStyle(fontSize: 17, height: 1.4)),
          ),
        ),
        const SizedBox(height: 16),
        Text(tr('Een lange tight, een thermoshirt en een dun regenjack. Neem handschoenen mee en vertrek rustig.'), style: const TextStyle(fontSize: 19, height: 1.42)),
      ]);
}
