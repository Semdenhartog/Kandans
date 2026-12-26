import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runwise/core/theme.dart';
import 'package:runwise/features/auth/welcome_screen.dart';
import 'package:runwise/features/profile/share_moment.dart';
import 'package:runwise/shared/score_ring.dart';

void main() {
  testWidgets('welkomscherm werkt ook zonder weer (geen internet)', (t) async {
    t.view.physicalSize = const Size(720, 1500);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [welcomeMomentProvider.overrideWith((ref) async => null)],
      child: MaterialApp(theme: buildTheme(), home: const WelcomeScreen()),
    ));
    await t.pump(const Duration(seconds: 2));
    expect(find.text('Maak een gratis account'), findsOneWidget);
    expect(find.text('Ik heb al een account'), findsOneWidget);
    expect(find.byType(MiniArc), findsNothing);
  });

  testWidgets('deelkaart toont het echte moment', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: ShareMomentBox(moment: ShareMoment(day: 'Morgen', time: '09:35', temp: '9°', wind: '17 km/u', score: 88)),
      ),
    ));
    await t.pump(const Duration(seconds: 2));
    expect(find.text('09:35'), findsOneWidget);
    expect(find.textContaining('17 km/u'), findsOneWidget);
    expect(find.text('18:40'), findsNothing);
  });
}
