import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../shared/art/wolkje.dart';
import '../../shared/widgets.dart';

/// Cloudy, je coach: groot genoeg om iemand te zijn. De hele rij gaat naar het gesprek.
class AskCloudy extends StatelessWidget {
  const AskCloudy({super.key, required this.mood});
  final WolkjeMood mood;

  @override
  Widget build(BuildContext context) => RwCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        onTap: () {
          HapticFeedback.selectionClick();
          context.go('/coach');
        },
        child: Row(children: [
          IgnorePointer(child: Wolkje(size: 64, mood: mood)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(tr('Vraag Cloudy, je coach'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: RwColors.text)),
          ),
          Icon(Icons.chevron_right, color: RwColors.subtle),
        ]),
      );
}
