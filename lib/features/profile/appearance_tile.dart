import 'package:flutter/material.dart';

import '../../core/appearance.dart';
import '../../core/theme.dart';
import '../../core/i18n.dart';
import '../../shared/language_picker.dart';

/// Ik: taal en het tabblad waarmee de app opent.
class AppearanceTile extends StatelessWidget {
  const AppearanceTile({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppearanceController.instance;
    final label = TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: RwColors.text);
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(tr('Taal'), style: label)), const LanguageButton()]),
          const SizedBox(height: 14),
          Text(tr('Openen op'), style: label),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [for (final e in AppearanceController.startTabs.entries) ButtonSegment(value: e.key, label: Text(tr(e.value)))],
              selected: {c.startTab},
              onSelectionChanged: (v) => c.setStartTab(v.first),
            ),
          ),
        ]),
      ),
    );
  }
}
