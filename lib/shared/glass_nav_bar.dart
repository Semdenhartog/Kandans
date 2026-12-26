import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Balk onderin: vlak in de kleur van de ondergrond, witte iconen. Wat gekozen is, is wit en vet; de rest grijs.
/// De balk ligt niet over de inhoud heen, zodat knoppen en lijsten er nooit achter verdwijnen.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({super.key, required this.selectedIndex, required this.onSelected, required this.destinations});

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    Color tint(Set<WidgetState> s) => s.contains(WidgetState.selected) ? RwColors.text : RwColors.subtle;
    return ColoredBox(
      color: RwColors.background,
      child: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            indicatorColor: Colors.transparent,
            overlayColor: WidgetStatePropertyAll(RwColors.text.withValues(alpha: 0.08)),
            iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 24, color: tint(s))),
            labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
                fontFamily: RwFonts.body, fontSize: 12.5, fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500, color: tint(s))),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              height: 68,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              selectedIndex: selectedIndex,
              animationDuration: const Duration(milliseconds: 200),
              onDestinationSelected: onSelected,
              destinations: destinations,
            ),
          ),
        ),
      ),
    );
  }
}
