import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../shared/art/wolkje.dart';

/// Het embleem van de coach: een gloeiende cirkel met sterretjes.
class CoachMark extends StatelessWidget {
  const CoachMark({this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Center(child: Wolkje(size: size, mood: size >= 48 ? WolkjeMood.gewoon : WolkjeMood.denkt, animate: size >= 48)),
      );
}

class CoachTyping extends StatefulWidget {
  const CoachTyping();

  @override
  State<CoachTyping> createState() => _CoachTypingState();
}

/// Drie stipjes die om de beurt opveren, naast het coach-embleem.
class _CoachTypingState extends State<CoachTyping> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const CoachMark(size: 28),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: RwColors.surface,
              border: Border.all(color: RwColors.hairline),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(RwRadius.m),
                topRight: Radius.circular(RwRadius.m),
                bottomRight: Radius.circular(RwRadius.m),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < 3; i++)
                  Builder(builder: (_) {
                    final p = ((_c.value - i * 0.15) % 1);
                    final up = p < 0.4 ? (p < 0.2 ? p / 0.2 : (0.4 - p) / 0.2) : 0.0;
                    return Transform.translate(
                      offset: Offset(0, -4 * up),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.lerp(RwColors.subtle, RwColors.accent, up),
                        ),
                      ),
                    );
                  }),
              ]),
            ),
          ),
          const SizedBox(width: 10),
          Text('Coach denkt na…', style: TextStyle(color: RwColors.subtle, fontSize: 13)),
        ]),
      );
}
