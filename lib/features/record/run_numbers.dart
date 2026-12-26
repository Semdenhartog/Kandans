import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../shared/rolling_text.dart';

/// Het hoofdcijfer tijdens het lopen: zo groot als past, links, met eronder een gele lijn die per kilometer
/// (of tot je doel) volloopt. Groeit bijna niet mee met grote letters: het cijfer is al groot genoeg.
class RunBigNumber extends StatelessWidget {
  const RunBigNumber({super.key, required this.value, required this.unit, required this.semanticLabel, this.size = 150, this.fraction, this.caption, this.captionColor});
  final String value, unit, semanticLabel;
  final double size;

  /// Voortgang van 0 tot 1; leeg = geen lijn.
  final double? fraction;
  final String? caption;
  final Color? captionColor;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Semantics(
          label: semanticLabel,
          excludeSemantics: true,
          child: MediaQuery.withNoTextScaling(
            child: SizedBox(
              height: size * 0.92,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: RollingText(value,
                    style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: size, fontWeight: FontWeight.w500, height: 1, letterSpacing: -size * 0.05)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(unit, style: TextStyle(color: RwColors.subtle, fontSize: 18)),
        if (fraction != null) ...[
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween(end: fraction!.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (_, f, _) => Container(
              height: 3,
              color: RwColors.bar,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(widthFactor: f, heightFactor: 1, child: ColoredBox(color: RwColors.spark)),
            ),
          ),
        ],
        if (caption != null) ...[
          const SizedBox(height: 8),
          Text(caption!, style: TextStyle(color: captionColor ?? RwColors.subtle, fontSize: 15, fontFeatures: rwTnum)),
        ],
      ]);
}

/// Knoppen tijdens het lopen: groot en ver uit elkaar, voor koude vingers en handschoenen.
/// Stoppen kan pas als je pauzeert, zodat je je run niet per ongeluk afsluit.
class RunControls extends StatelessWidget {
  const RunControls({super.key, required this.paused, required this.laps, required this.onPause, required this.onStop, this.onLap});
  final bool paused;
  final int laps;
  final VoidCallback onPause, onStop;

  /// Leeg als de rondeknop uit staat.
  final VoidCallback? onLap;

  @override
  Widget build(BuildContext context) {
    final second = paused
        ? _button('Stop', onStop, main: false)
        : onLap == null
            ? null
            : _button(laps == 0 ? 'Ronde' : 'Ronde ${laps + 1}', onLap!, main: false);
    return Row(children: [
      Expanded(child: _button(paused ? 'Verder' : 'Pauze', onPause, main: true)),
      if (second != null) ...[const SizedBox(width: 12), Expanded(child: second)],
    ]);
  }

  Widget _button(String label, VoidCallback onTap, {required bool main}) => SizedBox(
        height: 84,
        child: FilledButton(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            backgroundColor: main ? RwColors.button : RwColors.surfaceHigh,
            foregroundColor: main ? RwColors.accentDark : RwColors.text,
          ),
          onPressed: onTap,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
        ),
      );
}
