import 'dart:math' as math;

import 'package:flutter/material.dart';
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
import '../../shared/film.dart';
import '../../shared/language_picker.dart';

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
    return Scaffold(
      backgroundColor: RwColors.background,
      body: Stack(children: [
        const Positioned.fill(child: FilmPhoto(Film.mist, focus: 0.3)),
        const Positioned.fill(child: FilmScrim(from: 0.3)),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: math.max(0, box.maxHeight - 24)),
                child: IntrinsicHeight(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      const Text('Kadans', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      const LanguageButton(),
                    ]),
                    const Spacer(),
                    const SizedBox(height: 180),
                    Text('${tr('Loop op het beste moment')}.', style: RwText.big(52)),
                    const SizedBox(height: 12),
                    Text(tr('Kadans kijkt naar regen, wind en licht, en zegt wanneer jij het best kunt gaan.'), style: const TextStyle(fontSize: 17, height: 1.42)),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: switch (best.value) {
                        final m? => _Moment(m: m),
                        null => const SizedBox(width: double.infinity),
                      },
                    ),
                    const SizedBox(height: 26),
                    FilledButton(onPressed: () => context.go('/signup'), child: Text(tr('Maak een gratis account'))),
                    const SizedBox(height: 6),
                    TextButton(onPressed: () => context.go('/login'), child: Text(tr('Ik heb al een account'))),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Wat Kadans nu zou zeggen, met het echte weer in Barneveld.
class _Moment extends StatelessWidget {
  const _Moment({required this.m});
  final WelcomeMoment m;

  @override
  Widget build(BuildContext context) {
    final s = m.best, w = s.weather;
    final day = s.start.day == DateTime.now().day ? tr('Vandaag') : tr('Morgen');
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(trf('{dag} in Barneveld', {'dag': day}), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${Fmt.temp(w.feelsLike ?? w.temperature)}, ${weatherLabel(w.weatherCode).toLowerCase()}, ${Fmt.wind(w.windSpeed)}', style: TextStyle(fontSize: 15, color: RwColors.muted)),
          ]),
        ),
        const SizedBox(width: 12),
        Text(Fmt.time(s.start), style: RwText.big(46, color: RwColors.spark)),
      ]),
    );
  }
}
