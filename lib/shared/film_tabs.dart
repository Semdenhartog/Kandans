import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../core/motion.dart';

/// Tabs van Filmrol: alleen woorden, met een gele lijn onder de gekozen tab.
class FilmTabs<T> extends StatelessWidget {
  const FilmTabs({super.key, required this.items, required this.selected, required this.onChanged, this.padding = const EdgeInsets.symmetric(horizontal: 20)});
  final List<({T value, String label})> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: RwColors.border))),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: padding,
          child: Row(children: [
            for (final (i, it) in items.indexed) ...[
              if (i > 0) const SizedBox(width: 22),
              _tab(it.label, it.value == selected, () {
                if (it.value == selected) return;
                HapticFeedback.selectionClick();
                onChanged(it.value);
              }),
            ],
          ]),
        ),
      );

  Widget _tab(String label, bool on, VoidCallback onTap) => Semantics(
        button: true,
        selected: on,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: RwMotion.fast,
            constraints: const BoxConstraints(minHeight: 48, minWidth: 44),
            alignment: Alignment.center,
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: on ? RwColors.spark : Colors.transparent, width: 2))),
            child: Text(label, style: TextStyle(fontSize: 16, fontWeight: on ? FontWeight.w600 : FontWeight.w500, color: on ? RwColors.text : RwColors.subtle)),
          ),
        ),
      );
}
