import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/services/weather_service.dart';
import '../../domain/performance_model.dart';
import '../../domain/start_time_scoring.dart';
import '../../shared/glass_nav_bar.dart' show navGold, navInk;
import '../../shared/language_picker.dart';
import '../../shared/score_ring.dart';
import '../../shared/widgets.dart';

const _cream = Color(0xFFF1E9DC);

/// Het beste moment met het echte weer van nu, zonder account en zonder locatie te vragen (vaste plek: Barneveld).
final welcomeMomentProvider = FutureProvider.autoDispose<StartTimeScore?>((ref) async {
  final f = await ref
      .watch(weatherServiceProvider)
      .forecast(AppConfig.fallbackLatitude, AppConfig.fallbackLongitude, days: 2)
      .timeout(const Duration(seconds: 12));
  if (f.hours.isEmpty) return null;
  return StartTimePlanner(forecast: f, profile: PerformanceInsights.defaults, durationMinutes: 45).bestPrecise(TrainingType.easy);
});

/// Eerste scherm zonder account: je ziet meteen wat Kadans doet, daarna pas de vraag om een account.
/// Lukt het weer niet (geen internet), dan valt alleen de kaart weg.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final best = ref.watch(welcomeMomentProvider);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: navInk,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: navInk,
        body: Stack(children: [
          Positioned.fill(
            child: Image.asset('assets/foto/heide_goud.jpg', fit: BoxFit.cover, alignment: Alignment.topCenter,
                errorBuilder: (_, _, _) => const SizedBox.shrink()),
          ),
          // Bovenin licht genoeg voor de foto, onderin donker genoeg voor de tekst.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [navInk.withValues(alpha: 0.45), navInk.withValues(alpha: 0.30), navInk.withValues(alpha: 0.94), navInk],
                  stops: const [0, 0.28, 0.62, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 28)),
                  child: IntrinsicHeight(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Image.asset('assets/logo/k_goud.webp', height: 40, semanticLabel: 'Kadans'),
                        const Spacer(),
                        TextButtonTheme(
                          data: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: _cream)),
                          child: const LanguageButton(color: _cream),
                        ),
                      ]),
                      const Spacer(),
                      const SizedBox(height: 40),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.bottomCenter,
                        child: switch (best.value) {
                          final s? => _MomentCard(score: s),
                          null => const SizedBox(width: double.infinity),
                        },
                      ),
                      const SizedBox(height: 26),
                      Text(
                        '${tr('Loop op het beste moment')}.',
                        style: const TextStyle(
                            fontFamily: RwFonts.display, fontSize: 38, fontWeight: FontWeight.w800, height: 1.04, letterSpacing: -0.4, color: _cream),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tr('Kadans kijkt naar regen, wind en licht, en zegt wanneer jij het best kunt gaan.'),
                        style: TextStyle(fontSize: 16, height: 1.5, color: _cream.withValues(alpha: 0.82)),
                      ),
                      const SizedBox(height: 26),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: navGold,
                          foregroundColor: navInk,
                          minimumSize: const Size.fromHeight(60),
                          textStyle: const TextStyle(fontFamily: RwFonts.body, fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        onPressed: () => context.go('/signup'),
                        child: Text(tr('Maak een gratis account')),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: _cream, minimumSize: const Size.fromHeight(48)),
                        onPressed: () => context.go('/login'),
                        child: Text(tr('Ik heb al een account')),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// De kern van Kadans in één kaart: tijd, weer en score.
class _MomentCard extends StatelessWidget {
  const _MomentCard({required this.score});
  final StartTimeScore score;

  @override
  Widget build(BuildContext context) {
    final w = score.weather;
    final target = (score.start.hour * 60 + score.start.minute).toDouble();
    final day = score.start.day == DateTime.now().day ? tr('Vandaag') : tr('Morgen');
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: navInk.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(RwRadius.l),
        border: Border.all(color: navGold.withValues(alpha: 0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr('Live voorbeeld · Barneveld').toUpperCase(), style: SectionLabel.style(color: navGold).copyWith(fontSize: 11)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: CountUpText(
                value: target,
                from: math.max(0, target - 75),
                format: (v) => '${(v.round() ~/ 60).toString().padLeft(2, '0')}:${(v.round() % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(
                    fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: 60, fontWeight: FontWeight.w800, height: 1, letterSpacing: -1.5, color: _cream),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ScoreRing(score: score.score, size: 62, color: navGold, track: _cream.withValues(alpha: 0.16)),
        ]),
        const SizedBox(height: 8),
        Text(
          '$day · ${Fmt.temp(w.feelsLike ?? w.temperature)} · ${weatherLabel(w.weatherCode).toLowerCase()} · ${Fmt.wind(w.windSpeed)}',
          style: TextStyle(fontSize: 14, color: _cream.withValues(alpha: 0.82)),
        ),
      ]),
    );
  }
}
