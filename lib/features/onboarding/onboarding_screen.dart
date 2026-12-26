import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../shared/film.dart';
import '../../core/theme.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/location_service.dart';
import '../../data/services/notification_service.dart';
import '../../domain/availability.dart';
import '../../domain/run_goal.dart';
import '../../domain/start_time_scoring.dart';
import '../../shared/kadans_voice_chooser.dart';
import '../../shared/language_picker.dart';
import '../../shared/widgets.dart';
import '../dashboard/dashboard_providers.dart';
import '../planner/availability_provider.dart';
import '../planner/roster_screen.dart' show openRosterScreen;
import '../profile/member_card.dart';
import 'package:runwise/core/error_reporter.dart';
import 'package:runwise/core/motion.dart';

const _doneKey = 'onboarding_done_v1';

Future<bool> onboardingDone() async {
  try {
    return (await SharedPreferences.getInstance()).getBool(_doneKey) ?? false;
  } catch (_) {
    return true; // Bij twijfel niet steeds opnieuw tonen.
  }
}

Future<void> _markDone() async {
  try {
    await (await SharedPreferences.getInstance()).setBool(_doneKey, true);
  } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'onboarding_screen.dart'); }
}

/// Wat de gebruiker na de rondleiding wil doen.
enum OnboardingNext { today, connect, route, race }

/// Snelle keuzes voor "wanneer loop je meestal?" (sleutel uit [Availability.preset]).
const _whenChoices = [
  ('ochtend', 'Vroeg in de ochtend', Icons.wb_twilight),
  ('werk', 'Na het werk, weekend overdag', Icons.work_outline),
  ('avond', 'In de avond', Icons.nights_stay_outlined),
  ('altijd', 'Wisselend (bijv. diensten)', Icons.shuffle),
];

/// Toont de rondleiding als die nog niet is gezien. Geeft de gekozen vervolgstap terug.
Future<OnboardingNext?> showOnboardingIfNeeded(BuildContext context) async {
  if (await onboardingDone()) return null;
  if (!context.mounted) return null;
  final next = await Navigator.of(context).push<OnboardingNext>(
    MaterialPageRoute(fullscreenDialog: true, builder: (_) => OnboardingScreen()),
  );
  await _markDone();
  return next ?? OnboardingNext.today;
}

// Vaste donker-goud kleuren: welkom en ledenkaart zijn altijd donker, ook als de app licht staat
// (net als Premium, de ledenkaart en de voet van kadans.fit).
const _ink = Color(0xFF0A0A0A);
const _inkHigh = Color(0xFF2A2A28);
const _cream = Color(0xFFFFFFFF);
const _creamSoft = Color(0xFFFFFFFF);
const _gold = Color(0xFFFFFFFF);

/// Rondleiding bij de eerste keer openen, in de stijl van kadans.fit:
/// welkom (donker-goud) → drie korte vragen → coachstem → je eerste advies, live → je ledenkaart.
/// Elke stap is over te slaan; ook later terug te zien via Ik → Hulp.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});

  /// Voor schermafbeeldingen: op welke pagina beginnen.
  final int initialPage;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final _pages = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;
  RunGoal? _goal;
  String? _when;
  bool _reminder = false;

  static const _count = 6;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.selectionClick();
    _pages.nextPage(duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  void _back() => _pages.previousPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);

  Future<void> _skip() async {
    await markLocationExplained();
    if (mounted) Navigator.pop(context, OnboardingNext.today);
  }

  bool get _darkPage => _page == 0 || _page == _count - 1;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _WelcomePage(onStart: _next),
      _QuestionPage(
        number: 1, ready: _goal != null, onNext: _next,
        title: tr('Waarvoor loop je?'),
        text: tr('Dan houdt de coach daar rekening mee. Kies je een wedstrijd, dan zet je hem aan het eind meteen in de app.'),
        children: [
          for (final g in RunGoal.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _Choice(
                label: tr(g.label),
                selected: _goal == g,
                onTap: () async {
                  setState(() => _goal = g);
                  await saveRunGoal(g);
                  await Future<void>.delayed(RwMotion.normal);
                  if (mounted) _next();
                },
              ),
            ),
        ],
      ),
      _QuestionPage(
        number: 2, ready: _when != null || _reminder, onNext: _next,
        title: tr('Wanneer loop je meestal?'),
        text: tr('Kadans zoekt je beste moment alleen binnen die tijden. Je past ze altijd aan in de weekplanner.'),
        children: [
          for (final (key, label, icon) in _whenChoices)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _Choice(
                label: tr(label),
                icon: icon,
                selected: _when == key,
                onTap: () async {
                  setState(() => _when = key);
                  await saveAvailability(ref, Availability.preset(key));
                },
              ),
            ),
          // Diensten? Dan meteen je rooster koppelen: Kadans plant dan nooit een run tijdens je dienst.
          if (_when == 'altijd')
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: () => openRosterScreen(context),
                icon: const Icon(Icons.event_busy_outlined),
                label: Text(tr('Koppel je rooster: nooit een run tijdens je dienst')),
              ),
            ),
          Material(type: MaterialType.transparency, child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _reminder,
            title: Text(tr('Elke ochtend je beste moment als melding')),
            subtitle: Text(tr('Eén melding per dag, geen reclame. Je telefoon vraagt zo om toestemming.'),
                style: TextStyle(color: RwColors.muted)),
            onChanged: (on) async {
              final ok = await NotificationService.instance.setEnabled(on);
              if (mounted) setState(() => _reminder = on && ok);
            },
          )),
        ],
      ),
      _QuestionPage(
        number: 3, onNext: _next, // er staat altijd al een stem gekozen
        title: tr('Kies je coachstem'),
        text: tr('Deze stem praat tijdens het lopen: tempo, afstand en afslagen. Tik op de afspeelknop voor een kort voorbeeld. '
            'Je wisselt later altijd bij Opnemen → Stem.'),
        children: [
          const KadansVoiceChooser(),
        ],
      ),
      _AdvicePage(onNext: _next, active: _page == 4),
      _MemberPage(
        goal: _goal,
        onDone: (next) => Navigator.pop(context, next),
      ),
    ];

    final dark = _darkPage;
    final fg = dark ? _cream : RwColors.text;
    final soft = dark ? _creamSoft : RwColors.muted;

    // Terugknop van Android: eerst een stap terug in de rondleiding, pas op de eerste stap sluiten.
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _back();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (dark || RwColors.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: dark ? _ink : RwColors.background, systemNavigationBarIconBrightness: dark || RwColors.isDark ? Brightness.light : Brightness.dark),
        child: Scaffold(
          backgroundColor: dark ? _ink : RwColors.background,
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            decoration: BoxDecoration(color: dark ? _ink : RwColors.background),
            child: SafeArea(
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
                  child: Row(children: [
                    AnimatedOpacity(
                      opacity: _page > 0 ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: IconButton(
                        tooltip: tr('Vorige'),
                        icon: Icon(Icons.arrow_back, color: fg),
                        onPressed: _page > 0 ? _back : null,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '', // de lijn eronder toont al hoe ver je bent
                        style: SectionLabel.style(color: soft),
                      ),
                    ),
                    if (_page == 0) Theme(data: Theme.of(context).copyWith(iconTheme: IconThemeData(color: fg)), child: const LanguageButton()),
                    if (_page < _count - 1)
                      TextButton(
                        style: TextButton.styleFrom(foregroundColor: soft),
                        onPressed: _skip,
                        child: Text(tr('Later')),
                      ),
                  ]),
                ),
                // Dunne lijn die meegroeit met je voortgang.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(children: [
                      Container(height: 3, color: RwColors.bar),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        height: 3,
                        width: c.maxWidth * (_page + 1) / _count,
                        color: RwColors.spark,
                      ),
                    ]),
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: pages,
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

bool _still(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Laat een stuk inhoud zacht omhoog en in beeld komen, met vertraging (zoals op kadans.fit).
class _Rise extends StatelessWidget {
  const _Rise({required this.child, this.delay = 0, this.distance = 18});
  final Widget child;
  final int delay;
  final double distance;

  @override
  Widget build(BuildContext context) {
    if (_still(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 800 + delay),
      curve: Interval(delay / (800 + delay), 1, curve: Curves.easeOutCubic),
      builder: (_, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, distance * (1 - t)), child: c)),
      child: child,
    );
  }
}

/// 1 · Welkom: een foto, één zin, één knop.
class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        const FilmPhoto(Film.goud, focus: 0.36),
        const FilmScrim(from: 0.35),
        LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 20),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SizedBox(height: 220),
                _Rise(delay: 200, child: Text('${tr('Wij kijken naar het weer.')} ${tr('Jij loopt.')}', style: RwText.big(50))),
                const SizedBox(height: 14),
                _Rise(delay: 400, child: Text(tr('Drie korte vragen, dan zie je meteen jouw beste moment om te lopen.'), style: const TextStyle(fontSize: 17, height: 1.45))),
                const SizedBox(height: 26),
                _DarkButton(label: tr('Begin'), onPressed: onStart),
              ]),
            ),
          ),
        ),
      ]);
}

/// Hoofdknop van de rondleiding.
class _DarkButton extends StatelessWidget {
  const _DarkButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        child: Text(label),
      );
}

/// Vragen-pagina in papierstijl: nummer, grote kop, uitleg, keuzes onderin binnen bereik van je duim.
class _QuestionPage extends StatelessWidget {
  const _QuestionPage({required this.number, required this.title, required this.text, required this.children, required this.onNext, this.ready = true});
  final bool ready;
  final VoidCallback onNext;
  final int number;
  final String title;
  final String text;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(children: [
        Expanded(child: LayoutBuilder(builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - 8),
            child: IntrinsicHeight(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SizedBox(height: 28),
                _Rise(
                  delay: 120,
                  child: Text(title,
                      style: TextStyle(
                          fontFamily: RwFonts.display, fontSize: 40, fontWeight: FontWeight.w500, height: 1.03, letterSpacing: -1.7, color: RwColors.text)),
                ),
                const SizedBox(height: 12),
                _Rise(delay: 240, child: Text(text, style: TextStyle(color: RwColors.muted, fontSize: 15.5, height: 1.5))),
                const Spacer(),
                const SizedBox(height: 24),
                _Rise(delay: 360, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
              ]),
            ),
          ),
        ))),
        // Vast onderin: op kleinere telefoons viel de knop uit beeld.
        Container(
          constraints: const BoxConstraints(minHeight: 72),
          alignment: Alignment.center,
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 14),
          child: ready ? KadansButton(label: tr('Verder'), onPressed: onNext) : TextButton(onPressed: onNext, child: Text(tr('Sla over'))),
        ),
      ]);
}

/// Grote keuzeknop voor de vragen: papier met fijne rand, gekozen = donker blok (zoals de knoppen op de site).
class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap, this.icon});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final darkBlock = RwColors.button;
    final onBlock = RwColors.accentDark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: selected ? darkBlock : RwColors.surface,
        borderRadius: BorderRadius.circular(RwRadius.s),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(RwRadius.s),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(children: [
              if (icon != null) ...[Icon(icon, size: 22, color: selected ? onBlock : RwColors.text), const SizedBox(width: 12)],
              Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: selected ? onBlock : RwColors.text)),
              ),
              if (selected) Icon(Icons.check, size: 20, color: onBlock),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 5 · Je eerste advies, live: na toestemming voor je locatie bouwt het advies zich op over de sfeerfoto,
/// en de tijd telt op naar jouw beste moment.
class _AdvicePage extends ConsumerStatefulWidget {
  const _AdvicePage({required this.onNext, required this.active});
  final VoidCallback onNext;
  final bool active;

  @override
  ConsumerState<_AdvicePage> createState() => _AdvicePageState();
}

class _AdvicePageState extends ConsumerState<_AdvicePage> {
  bool _asking = false;
  bool _asked = false;
  String? _note;

  Future<void> _ask() async {
    setState(() => _asking = true);
    await markLocationExplained();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _note = tr('Locatie staat uit op je telefoon. Kadans gebruikt nu je thuisplaats of Barneveld.');
      } else {
        var p = await Geolocator.checkPermission();
        if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
        if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
          _note = tr('Geen probleem. Kadans gebruikt dan het weer van Barneveld; je kunt dit later aanzetten.');
        }
      }
    } catch (_) {
      _note = tr('Dat lukte niet. Je kunt het later aanzetten in de instellingen van je telefoon.');
    }
    ref.invalidate(weatherLocationProvider);
    ref.invalidate(forecastProvider);
    if (mounted) setState(() {
      _asking = false;
      _asked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight - 20),
          child: IntrinsicHeight(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _PhotoHead(asked: _asked),
              if (_asked)
                Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 0), child: _LiveAdvice(note: _note))
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Text(
                    tr('Alleen terwijl je de app gebruikt. We bewaren hooguit een grove thuisplaats (afgerond op ~1 km) en delen je locatie met niemand.'),
                    style: TextStyle(color: RwColors.subtle, fontSize: 15, height: 1.45),
                  ),
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _asked
                    ? KadansButton(label: tr('Mooi, verder'), onPressed: widget.onNext)
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        KadansButton(
                          label: _asking ? tr('Even rekenen…') : tr('Toon mijn moment'),
                          icon: Icons.my_location,
                          onPressed: _asking ? null : _ask,
                        ),
                        TextButton(
                          onPressed: () async {
                            await markLocationExplained();
                            setState(() => _asked = true);
                          },
                          child: Text(tr('Zonder locatie verder')),
                        ),
                      ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PhotoHead extends StatelessWidget {
  const _PhotoHead({required this.asked});
  final bool asked;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 380,
        child: Stack(fit: StackFit.expand, children: [
          const FilmPhoto(Film.bos, focus: 0.36),
          const FilmScrim(from: 0.4),
          Positioned(
            left: 20,
            right: 20,
            bottom: 8,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(asked ? tr('Dit is jouw moment.') : tr('Het weer op jouw plek.'), style: RwText.big(46)),
              const SizedBox(height: 10),
              Text(
                asked
                    ? tr('Berekend op het weer van de komende uren, de wind en jouw tijden.')
                    : tr('Sta je locatie toe, dan rekent Kadans meteen jouw beste moment uit.'),
                style: const TextStyle(fontSize: 17, height: 1.42),
              ),
            ]),
          ),
        ]),
      );
}

class _LiveAdvice extends ConsumerWidget {
  const _LiveAdvice({this.note});
  final String? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecast = ref.watch(forecastProvider);
    final availability = ref.watch(availabilityProvider).value ?? Availability.always;
    final still = _still(context);
    final card = Container(
      color: RwColors.background,
      child: forecast.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2))),
        ),
        error: (_, _) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: Text(tr('Het weer laden lukt nu niet. Op Vandaag zie je zo je beste moment.'), style: TextStyle(color: RwColors.muted)),
        ),
        data: (f) {
          if (f.hours.isEmpty) {
            return Text(tr('Het weer laden lukt nu niet. Op Vandaag zie je zo je beste moment.'), style: TextStyle(color: RwColors.muted));
          }
          final planner = StartTimePlanner(forecast: f, profile: ref.watch(insightsProvider), availability: availability);
          final best = planner.bestPrecise(TrainingType.easy) ?? planner.scoreAll(TrainingType.easy).reduce((a, b) => b.score > a.score ? b : a);
          final w = best.weather;
          final now = DateTime.now();
          final day = best.start.day == now.day ? tr('Vandaag') : (best.start.difference(now).inHours < 36 ? tr('Morgen') : Fmt.date(best.start));
          final target = (best.start.hour * 60 + best.start.minute).toDouble();
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(trf('Jouw beste moment, {dag}', {'dag': day.toLowerCase()}), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: CountUpText(
                value: target,
                from: math.max(0, target - 75),
                format: (v) {
                  final m = v.round();
                  return '${m ~/ 60}:${(m % 60).toString().padLeft(2, '0')}';
                },
                style: RwText.big(112),
              ),
            ),
            const SizedBox(height: 8),
            Text('${Fmt.temp(w.feelsLike ?? w.temperature)}, ${Fmt.wind(w.windSpeed)}. ${note ?? '${tr('Weer')}: ${ref.watch(weatherLocationProvider).value?.label ?? '…'}.'}',
                style: TextStyle(color: RwColors.muted, fontSize: 17, height: 1.4)),
          ]);
        },
      ),
    );
    if (still) return card;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 90 * (1 - t)), child: c)),
      child: card,
    );
  }
}

/// 6 · Klaar: jouw naam op de foto die je straks bij Ik ziet.
class _MemberPage extends ConsumerWidget {
  const _MemberPage({required this.goal, required this.onDone});
  final RunGoal? goal;
  final ValueChanged<OnboardingNext> onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(profileProvider).value;
    final name = (p?.fullName?.trim().isNotEmpty ?? false) ? p!.fullName!.trim() : (p?.displayName ?? '');
    final first = name.split(' ').first;
    return Stack(fit: StackFit.expand, children: [
      const FilmPhoto(Film.donker, focus: 0.34),
      const FilmScrim(from: 0.35),
      LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - 16),
            child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 200),
              Text(first.isEmpty ? tr('Je bent klaar.') : trf('Je bent klaar, {naam}.', {'naam': first}), style: RwText.big(50)),
              const SizedBox(height: 12),
              Text(tr('Na je eerste run zie je hier je kilometers.'), style: const TextStyle(fontSize: 17, height: 1.45)),
              const SizedBox(height: 26),
              if (goal == RunGoal.race) ...[
                _DarkButton(label: tr('Mijn wedstrijd toevoegen'), onPressed: () => onDone(OnboardingNext.race)),
                TextButton(onPressed: () => onDone(OnboardingNext.today), child: Text(tr('Naar mijn beste moment van vandaag'))),
              ] else
                _DarkButton(label: tr('Naar Vandaag'), onPressed: () => onDone(OnboardingNext.today)),
              TextButton(onPressed: () => onDone(OnboardingNext.connect), child: Text(tr('Strava of horloge koppelen'))),
              TextButton(onPressed: () => onDone(OnboardingNext.route), child: Text(tr('Eerst een rondje maken'))),
            ]),
          ),
        ),
      ),
    ]);
  }
}
