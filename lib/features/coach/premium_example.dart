import 'package:flutter/material.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../shared/widgets.dart' show SectionLabel;

/// Laat zien wat je krijgt in plaats van het te beschrijven: één vraag en één antwoord, duidelijk als voorbeeld.
/// Altijd in de donker-gouden stijl van Premium.
class PremiumExample extends StatelessWidget {
  const PremiumExample({super.key, required this.gold});
  final Color gold;

  @override
  Widget build(BuildContext context) {
    Widget bubble(String text, {required bool mine}) => Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.only(left: mine ? 44 : 0, right: mine ? 0 : 24, top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: mine ? gold.withValues(alpha: 0.18) : rwZandAvond.surfaceHigh,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(mine ? 18 : 4),
                bottomRight: Radius.circular(mine ? 4 : 18),
              ),
              border: Border.all(color: gold.withValues(alpha: mine ? 0.35 : 0.16)),
            ),
            child: Text(text, style: TextStyle(color: rwZandAvond.text, fontSize: 14.5, height: 1.4)),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('Voorbeeld').toUpperCase(), textAlign: TextAlign.center, style: SectionLabel.style(color: rwZandAvond.subtle).copyWith(fontSize: 11)),
      bubble(tr('Morgen is het 3 graden en nat. Wat trek ik aan?'), mine: true),
      bubble(tr('Een lange tight, een thermoshirt en een dun regenjack. Neem handschoenen mee en vertrek rustig.'), mine: false),
    ]);
  }
}
