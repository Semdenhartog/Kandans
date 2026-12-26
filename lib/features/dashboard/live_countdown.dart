import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';

/// "Nog 54:12" tot het beste moment, tikt elke seconde. Alleen binnen 6 uur; daarna of daarvoor niets.
/// Met een kloppend stipje, behalve bij "minder beweging".
class LiveCountdown extends StatefulWidget {
  const LiveCountdown({super.key, required this.at});
  final DateTime at;

  /// Laat de aftelling zien voor dit moment?
  static bool applies(DateTime at, {DateTime? now}) {
    final left = at.difference(now ?? DateTime.now());
    return left > Duration.zero && left <= const Duration(hours: 6);
  }

  @override
  State<LiveCountdown> createState() => _LiveCountdownState();
}

class _LiveCountdownState extends State<LiveCountdown> with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      // Niet bijwerken als Vandaag niet in beeld is (accu).
      if (mounted && TickerMode.of(context)) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.disableAnimationsOf(context) ? _pulse.stop() : _pulse.repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  /// "1:05:09" of "54:12".
  static String format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.at.difference(DateTime.now());
    if (left <= Duration.zero) return const SizedBox.shrink();
    // Wrap: met grote letters loopt de zin door op de volgende regel in plaats van over de rand.
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
      AnimatedBuilder(
        animation: _pulse,
        builder: (_, _) => Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: RwColors.accent,
            boxShadow: [BoxShadow(color: RwColors.accent.withValues(alpha: (1 - _pulse.value) * 0.5), spreadRadius: _pulse.value * 6)],
          ),
        ),
      ),
      const SizedBox(width: 10),
      Text(tr('Nog'), style: TextStyle(color: RwColors.muted)),
      const SizedBox(width: 6),
      Text(format(left), style: TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontWeight: FontWeight.w500, fontSize: 18, color: RwColors.text, letterSpacing: -0.7)),
      const SizedBox(width: 6),
      Text(tr('tot je beste moment'), style: TextStyle(color: RwColors.muted)),
    ]);
  }
}
