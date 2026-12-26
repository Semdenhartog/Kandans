import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Ondergrond van elk scherm: effen, in de kleur van Filmrol.
class RwAura extends StatelessWidget {
  const RwAura({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(child: ColoredBox(color: RwColors.background, child: const SizedBox.expand()));
}
