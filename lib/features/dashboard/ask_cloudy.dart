import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/i18n.dart';
import '../../shared/art/wolkje.dart';

/// Cloudy gluurt over de advieskaart, met een klein label ernaast. Het hele vlak gaat naar de coach.
class AskCloudy extends StatelessWidget {
  const AskCloudy({required this.mood});
  final WolkjeMood mood;

  static const _goud = Color(0xFFD9BF92);

  @override
  Widget build(BuildContext context) {
    final label = tr('vraag Cloudy');
    return Semantics(
      button: true,
      label: tr('Vraag Cloudy, je coach'),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          context.go('/coach');
        },
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.42),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _goud.withValues(alpha: 0.55)),
            ),
            child: Text(
              '${label[0].toUpperCase()}${label.substring(1)}',
              style: const TextStyle(color: _goud, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Wolkje(size: 52, mood: mood),
        ]),
      ),
    );
  }
}
