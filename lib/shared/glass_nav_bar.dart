import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Donker espresso en champagne-goud, zoals de Kadans-knop en de ledenkaart (in licht én donker gelijk).
const navInk = Color(0xFF211A14);
const navGold = Color(0xFFD9BF92);

/// Zwevende navigatiebalk: een slanke, donkere capsule met gouden accenten.
///
/// Bewust effen, geen glas: het glas werd op echte telefoons een grijs vlak. Wat gekozen is, wordt goud; er is geen
/// gekleurd blok achter het icoon. De balk ligt níét over de inhoud heen (geen `extendBody`), zodat lijsten en
/// knoppen nooit achter de balk verdwijnen.
class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(34);
    final soft = Colors.white.withValues(alpha: 0.62);
    Color tint(Set<WidgetState> s) => s.contains(WidgetState.selected) ? navGold : soft;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: navInk,
            borderRadius: shape,
            border: Border.all(color: navGold.withValues(alpha: 0.22)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 22, offset: const Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: shape,
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                indicatorColor: Colors.transparent,
                overlayColor: WidgetStatePropertyAll(navGold.withValues(alpha: 0.10)),
                iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(size: 24, color: tint(s))),
                labelTextStyle: WidgetStateProperty.resolveWith(
                  (s) => TextStyle(
                    fontFamily: RwFonts.body,
                    fontSize: 11.5,
                    fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
                    color: tint(s),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: NavigationBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  height: 68,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  selectedIndex: selectedIndex,
                  animationDuration: const Duration(milliseconds: 300),
                  onDestinationSelected: onSelected,
                  destinations: destinations,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
