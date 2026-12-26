import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Vlak voor cijfers of knoppen die op een kaart of foto liggen: effen donker, zodat het buiten leesbaar blijft.
class GlassPanel extends StatelessWidget {
  const GlassPanel({super.key, required this.child, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: RwColors.background.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(RwRadius.s)),
        child: Padding(padding: padding, child: child),
      );
}
