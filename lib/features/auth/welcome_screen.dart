import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/models/models.dart';
import '../../data/services/weather_service.dart';
import '../../domain/performance_model.dart';
import '../../domain/start_time_scoring.dart';
import '../../shared/glass_nav_bar.dart' show navInk;
import '../../shared/language_picker.dart';
import '../../shared/art/day_arc.dart';
import '../../shared/score_ring.dart';

const _cream = Color(0xFFF1E9DC);

/// Het beste moment met het echte weer van nu, zonder account en zonder locatie te vragen (vaste plek: Barneveld).
typedef WelcomeMoment = ({StartTimeScore best, Map<int, int> hours});

final welcomeMomentProvider = FutureProvider.autoDispose<WelcomeMoment?>((ref) async {
  final f = await ref
      .watch(weatherServiceProvider)
      .forecast(AppConfig.fallbackLatitude, AppConfig.fallbackLongitude, days: 2)
      .timeout(const Duration(seconds: 12));
  if (f.hours.isEmpty) return null;
  return welcomeMoment(f);
});

/// Het beste moment en de uren van die dag, voor een gewone rustige duurloop.
WelcomeMoment? welcomeMoment(Forecast f) {
  final planner = StartTimePlanner(forecast: f, profile: PerformanceInsights.defaults, durationMinutes: 45);
  final best = planner.bestPrecise(TrainingType.easy);
  if (best == null) return null;
  return (best: best, hours: {for (final s in planner.scoreAll(TrainingType.easy)) if (s.start.day == best.start.day) s.start.hour: s.score});
}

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
                          final m? => _Moment(m: m),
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
                          backgroundColor: Colors.white,
                          foregroundColor: navInk,
                          shape: const StadiumBorder(),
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

/// De kern van Kadans in één beeld: de dagboog, de tijd en het weer. Zonder kader, direct op de foto.
class _Moment extends StatelessWidget {
  const _Moment({required this.m});
  final WelcomeMoment m;

  @override
  Widget build(BuildContext context) {
    final s = m.best, w = s.weather;
    final day = s.start.day == DateTime.now().day ? tr('Vandaag') : tr('Morgen');
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MiniArc(time: Fmt.time(s.start), hour: s.start.hour + s.start.minute / 60, score: s.score, scores: m.hours, height: 176),
      const SizedBox(height: 4),
      Text(
        '$day · ${Fmt.temp(w.feelsLike ?? w.temperature)} · ${weatherLabel(w.weatherCode).toLowerCase()} · ${Fmt.wind(w.windSpeed)}',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      const SizedBox(height: 4),
      Text(tr('Live voorbeeld · Barneveld'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: arcGold)),
    ]);
  }
}
