import 'package:flutter/material.dart';

import 'theme.dart';

/// Schakelaar: uit is rustig grijs zonder rand, aan is één volle kleur.
SwitchThemeData kadansSwitchTheme() => SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? RwColors.accentDark : RwColors.palette.surface),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? RwColors.button : RwColors.bar),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbIcon: const WidgetStatePropertyAll(Icon(Icons.circle, color: Colors.transparent)), // even groot, aan én uit
    );
