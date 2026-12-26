// Schermafbeeldingen van de belangrijkste schermen met voorbeeldgegevens.
// Draait in de cloud (workflow "Schermen"): flutter test test_screens --update-goldens
// De plaatjes komen in test_screens/goldens en worden als artefact bewaard, zodat de
// layout bekeken kan worden zonder telefoon. Geen echte gebruikersgegevens.
import 'package:runwise/domain/custom_plan.dart';
import 'package:runwise/features/planner/custom_plan_screen.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart' show TileProvider, TileCoordinates, TileLayer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:runwise/shared/art/exercise_figure.dart';
import 'package:runwise/core/supabase.dart';
import 'package:runwise/features/profile/shoes_screen.dart';
import 'package:runwise/core/theme.dart';
import 'package:runwise/features/routes/route_map.dart' show debugMapTiles;
import 'package:runwise/features/routes/run_paths_layer.dart' show debugRunPaths;
import 'package:runwise/domain/run_paths.dart';
import 'package:runwise/domain/club_calendar.dart';
import 'package:runwise/data/services/club_events_service.dart';
import 'package:runwise/data/services/race_calendar_service.dart';
import 'package:runwise/domain/race_calendar.dart';
import 'package:runwise/features/community/race_calendar_ui.dart';
import 'package:runwise/data/models/models.dart';
import 'package:runwise/data/repositories/repositories.dart';
import 'package:runwise/data/services/air_quality_service.dart';
import 'package:runwise/data/services/location_service.dart';
import 'package:runwise/data/services/rain_service.dart';
import 'package:runwise/data/services/heart_rate_service.dart';
import 'package:runwise/data/services/run_recorder_service.dart';
import 'package:runwise/data/services/sync_service.dart';
import 'package:runwise/domain/run_recorder.dart';
import 'package:runwise/domain/route_turns.dart';
import 'package:runwise/domain/availability.dart';
import 'package:runwise/domain/geo.dart';
import 'package:runwise/domain/readiness.dart';
import 'package:runwise/domain/run_warnings.dart';
import 'package:runwise/domain/training_plan.dart';
import 'package:runwise/features/activities/activities_screen.dart';
import 'package:runwise/features/activities/activity_detail_screen.dart';
import 'package:runwise/features/activities/badges_screen.dart';
import 'package:runwise/features/activities/fitness_screen.dart';
import 'package:runwise/features/activities/strength_screen.dart';
import 'package:runwise/features/activities/year_story_screen.dart';
import 'package:runwise/domain/strength.dart';
import 'package:runwise/domain/route_geometry.dart';
import 'package:runwise/domain/poster_map.dart';
import 'package:runwise/data/services/poi_service.dart';
import 'package:runwise/features/coach/coach_screen.dart';
import 'package:runwise/features/coach/paywall_screen.dart';
import 'package:runwise/features/dashboard/dashboard_providers.dart';
import 'package:runwise/features/dashboard/dashboard_screen.dart';
import 'package:runwise/features/dashboard/month_challenge_card.dart';
import 'package:runwise/features/planner/availability_provider.dart';
import 'package:runwise/features/planner/training_plan_screen.dart';
import 'package:runwise/features/auth/login_screen.dart';
import 'package:runwise/features/auth/welcome_screen.dart';
import 'package:runwise/features/onboarding/onboarding_screen.dart';
import 'package:runwise/features/profile/privacy_screen.dart';
import 'package:runwise/features/profile/strava_archive_screen.dart';
import 'package:runwise/shared/glass_nav_bar.dart';
import 'package:runwise/shared/home_shell.dart';
import 'package:runwise/features/shop/shop_screen.dart';
import 'package:runwise/features/community/community_feed_screen.dart';
import 'package:runwise/data/services/community_feed_service.dart';
import 'package:runwise/data/services/social_service.dart';
import 'package:runwise/features/community/people_screen.dart';
import 'package:runwise/features/community/runner_profile_screen.dart';
import 'package:runwise/features/community/steps_contest_screen.dart';
import 'package:runwise/features/profile/share_app_screen.dart';
import 'package:runwise/features/community/share_to_feed.dart';
import 'package:runwise/domain/privacy_zone.dart';
import 'package:runwise/domain/run_pause.dart';
import 'package:runwise/data/services/run_pause_store.dart';
import 'package:runwise/features/profile/run_pause_tile.dart';
import 'package:runwise/features/activities/gps_spike_screen.dart';
import 'package:runwise/features/profile/profile_screen.dart';
import 'package:runwise/features/record/record_run_screen.dart';
import 'package:runwise/features/record/record_celebration_screen.dart';
import 'package:runwise/features/record/run_summary_screen.dart';
import 'package:runwise/domain/badges.dart' as bd;
import 'package:runwise/domain/best_efforts.dart';
import 'package:runwise/domain/run_streams.dart';
import 'package:runwise/features/routes/route_detail_screen.dart';
import 'package:runwise/features/routes/route_flyover_screen.dart';
import 'package:runwise/features/routes/routes_screen.dart';
import 'package:runwise/features/routes/poster_design.dart';
import 'package:runwise/features/routes/route_poster_screen.dart';
import 'package:runwise/features/routes/poster_order_screen.dart';
import 'package:runwise/features/activities/share_run_screen.dart' show RunShareCard;
import 'package:runwise/features/luxe/luxe.dart' show luxeAccessProvider;
import 'package:runwise/features/profile/shoe_replace_card.dart' show shoeShopProvider;
import 'package:runwise/domain/shoe_shop.dart';
import 'package:runwise/data/services/poster_order_service.dart';
import 'package:runwise/features/routes/strava_routes_screen.dart';
import 'package:runwise/features/profile/strava_history_screen.dart';
import 'package:runwise/features/challenges/challenges.dart';
import 'package:runwise/features/challenges/community_screen.dart';
import 'package:runwise/data/services/community_service.dart';
import 'package:runwise/domain/challenges.dart';
import 'package:runwise/features/planner/this_week_screen.dart';
import 'package:runwise/features/challenges/goals_screen.dart';

const _w = 412.0;

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final l = FontLoader(name);
    for (final f in files) {
      l.addFont(rootBundle.load(f));
    }
    await l.load();
  }

  const files = [
    'assets/fonts/SchibstedGrotesk-Regular.ttf',
    'assets/fonts/SchibstedGrotesk-Medium.ttf',
    'assets/fonts/SchibstedGrotesk-SemiBold.ttf',
    'assets/fonts/SchibstedGrotesk-Bold.ttf',
  ];
  await family('Schibsted', files);
  // Ook de standaardletter (Roboto), zodat er geen blokjes staan.
  await family('Roboto', files);
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (icons.existsSync()) {
      final l = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
      await l.load();
    }
  }
}

/// Kaarttegels uit test_screens/tegels (opgehaald door screens.yml), zodat kaarten echte straten tonen.
class _DiskTiles extends TileProvider {
  static final _empty = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');

  @override
  ImageProvider getImage(TileCoordinates c, TileLayer options) {
    final photo = options.urlTemplate?.contains('luchtfoto') ?? false;
    final f = File('test_screens/tegels/${photo ? 'foto' : 'grijs'}/${c.z}/${c.x}/${c.y}.${photo ? 'jpg' : 'png'}');
    final alt = File('test_screens/tegels/grijs/${c.z}/${c.x}/${c.y}.png');
    final file = f.existsSync() ? f : (alt.existsSync() ? alt : null);
    return MemoryImage(file == null ? _empty : file.readAsBytesSync());
  }
}

// ---------------------------------------------------------------- voorbeeldgegevens

final _now = DateTime.now();
// Echte rondjes in Amsterdam (over echte paden, via BRouter/OpenStreetMap), zodat kaarten en
// voorbeelden iets herkenbaars laten zien: Amsterdamse Bos, Vondelpark en langs de Amstel.
const _bosPoly = 'oak~Ho`w\\c@?JvPmELFxlAGhGEX?fAFHG|Oh@PXkE~L~IbAfBjA~DxApJp@dJnDfAj@BbCOlAH\\HZZ{@dBQl@K~@@nAV|A~AxCf@d@n@Lp@M^[fAsB^f@ZpA@rMHrAXfAb@dAn@l@hAPAfFLxAtBbINP`@TdAFn@\\v@rALf@@ZhAj@l@h@lCbAn@Fb@?p@m@Rs@BgCNc@`@@t@j@p@o@t@YXH?O~LFB{Ol@cf@R?\\aYu@QiBeAg@sAq@YyF{J}C}D{AgA_Cw@FsEPc@BYGu@iFe@IOQy@NkTs@GyAu@{BKOIqTq@YRcADWyg@UqCs@Ba@K}DHAoBmEDQo@A[Og]cLJ';
const _vondelPoly = 'ixq~Hccx\\\\lB`@hFd@x@R|D`AvFyArCY~@EdADx@_An@Ug@UKwEjBlHxb@jBhNh@Yb@~CdEcCf@OJrA`B`KJu@rAcFRmBFFBgAWmC}@mCE{@Ti@HoAQiAg@_B@i@Lq@fBa@V_@@uDc@iC{@_Cq@eHu@iDwAqB_Ak@aAOc@oAaBwBaAwFS}De@y@a@iF]mB';
const _amstelPoly = 'scp~Het|\\JhAdBa@XFzH{B`IcBpMoDN?BJdAWZg@~[{I`B]fAGr@{@H[|@uAlJ_LzAkA~As@VZCl@cAbB_Az@a@HA|@JXt@RpDu@pAMlBBxB\\v@b@~AjB|@bBnAnDvAdGb@dDTdE@tBC|B]fG?t@X|Bj@~B^z@r@\\rA?nCgArAKtDj@vBpAjFtFrB|@|BtAtCfApG`DtAZhBEfCeAp@_AjCyHRy@Fk@AqLVmEPiBr@iDzDyLjBoK`B}Gb@wAf@eAlAeBf@GhBx@TVnBjD`BrGd@fCXx@zA`B\\Pl@?tFuB~AMxBn@nEvBfDf@zCUdAU|@[nDyBrB{BYoAGw@nAyYH}DEcA]_CkFcNQIi@l@QEoA}D{J}VaBuEsVlXsFxFgFlEkFlDcCpAeHtC}EbBSl@Ab@LdFw@lD[[]cAk@sRaAsGBu@dBuF}BiC_@m@[yAMiBMc@POB_@YeAiA|@g@fAy]d[aAt@s@gAAvBkAlAcBhAk@N{NrA}EtBo@A}Ae@e@fE_DjD{@rAyKnMi@P_ClCu^`K]BWO_AXKZyPrE]ZiKnC]\\gEdAg@{E';
const _home = LatLng(52.3268, 4.87448);

/// Nep-stratenkaart rond een route (geen netwerk in de test): een licht scheef stratenraster,
/// een paar doorgaande wegen, een rivier, een meertje en een spoorlijn.
List<MapLine> _fakeMap(String polyline) {
  final pts = decodePolyline(polyline);
  final b = posterMapBounds(pts);
  final r = math.Random(3);
  final out = <MapLine>[];
  final dLat = (b.n - b.s), dLon = (b.e - b.w);
  for (var i = 0; i <= 26; i++) {
    final y = b.s + dLat * i / 26 + (r.nextDouble() - 0.5) * dLat * 0.01;
    out.add(MapLine(i % 7 == 3 ? MapLineKind.path : MapLineKind.minor,
        [for (var k = 0; k <= 12; k++) LatLng(y + math.sin(k / 2 + i) * dLat * 0.004, b.w + dLon * k / 12)]));
  }
  for (var i = 0; i <= 22; i++) {
    final x = b.w + dLon * i / 22;
    out.add(MapLine(i % 5 == 2 ? MapLineKind.path : MapLineKind.minor,
        [for (var k = 0; k <= 12; k++) LatLng(b.s + dLat * k / 12, x + dLon * 0.03 * k / 12 + math.cos(k + i) * dLon * 0.003)]));
  }
  out.add(MapLine(MapLineKind.major, [LatLng(b.s, b.w + dLon * 0.1), LatLng(b.n, b.w + dLon * 0.75)]));
  out.add(MapLine(MapLineKind.major, [LatLng(b.s + dLat * 0.62, b.w), LatLng(b.s + dLat * 0.55, b.e)]));
  out.add(MapLine(MapLineKind.rail, [LatLng(b.s + dLat * 0.9, b.w), LatLng(b.s + dLat * 0.7, b.e)]));
  out.add(MapLine(MapLineKind.water, [
    for (var k = 0; k <= 30; k++) LatLng(b.s + dLat * (0.15 + 0.08 * math.sin(k / 4)), b.w + dLon * k / 30),
  ]));
  final c = LatLng(b.s + dLat * 0.78, b.w + dLon * 0.22);
  out.add(MapLine(MapLineKind.waterArea, [
    for (var k = 0; k <= 24; k++)
      LatLng(c.lat + dLat * 0.05 * math.sin(k / 24 * 2 * math.pi), c.lon + dLon * 0.08 * math.cos(k / 24 * 2 * math.pi)),
  ]));
  out.sort((a, b) => a.kind.index.compareTo(b.kind.index));
  return out;
}

final _routes = [
  RunRoute(
      id: 'r1',
      name: 'Rondje bos',
      source: 'generated',
      distanceMeters: 8390,
      startLatitude: 52.3268,
      startLongitude: 4.87448,
      polyline: _bosPoly,
      elevationGainMeters: 7,
      estimatedDurationSeconds: 2760,
      elevationProfile: [for (var i = 0; i <= 83; i++) ElevationSample(i * 100.0, -3 + 1.6 * math.sin(i / 9) + 0.6 * math.sin(i / 3.3))],
      isFavorite: true),
  RunRoute(
      id: 'r2',
      name: 'Rondje Vondelpark',
      source: 'drawn',
      distanceMeters: 3060,
      startLatitude: 52.36117,
      startLongitude: 4.88002,
      polyline: _vondelPoly,
      elevationGainMeters: 3,
      estimatedDurationSeconds: 1000),
  RunRoute(
      id: 'r3',
      name: 'Langs de Amstel',
      source: 'gpx_upload',
      distanceMeters: 13620,
      startLatitude: 52.35274,
      startLongitude: 4.90323,
      polyline: _amstelPoly,
      elevationGainMeters: 9,
      estimatedDurationSeconds: 4700),
];

final _runs = () {
  final rnd = math.Random(7);
  final out = <Activity>[];
  // Ruim een jaar aan runs: zo ziet een logboek eruit als je Kadans al een tijd gebruikt.
  for (var d = 1; d < 430; d++) {
    if (d % 7 == 2 || d % 7 == 5 || rnd.nextDouble() < 0.12) continue;
    final day = _now.subtract(Duration(days: d));
    final long = day.weekday == DateTime.sunday;
    // Lange duurloop langs de Amstel op zondag, verder het Amsterdamse Bos of twee rondjes Vondelpark.
    final route = long ? _routes[2] : (rnd.nextDouble() < 0.65 ? _routes[0] : _routes[1]);
    final km = route.distanceMeters / 1000 * (route.id == 'r2' ? 2 : 1) + rnd.nextDouble() * 0.15;
    final pace = (long ? 345 : 320) + rnd.nextDouble() * 30 - (430 - d) * 0.05;
    out.add(Activity(
      id: 'a$d',
      startedAt: DateTime(day.year, day.month, day.day, d.isEven ? 7 : 18, 30),
      distanceMeters: km * 1000,
      movingTimeSeconds: (km * pace).round(),
      source: 'runwise',
      routeId: route.id,
      averageHeartRate: 138 + rnd.nextInt(25),
      elevationGainMeters: 2 + rnd.nextDouble() * 9,
      temperatureCelsius: 8 + rnd.nextDouble() * 14,
      feelsLikeCelsius: 6 + rnd.nextDouble() * 14,
      windSpeedKmh: 8 + rnd.nextDouble() * 25,
      windDirectionDegrees: rnd.nextDouble() * 360,
      humidityPct: 60 + rnd.nextDouble() * 35,
      trackPolyline: route.polyline,
      feel: 1 + rnd.nextInt(3),
      bestEfforts: {'1000': pace * 0.92, '5000': pace * 5 * 0.97, if (km >= 10) '10000': pace * 10},
      aiSummary: out.isEmpty
          ? 'Mooi gelijkmatig gelopen: je laatste kilometers waren zelfs iets sneller dan de eerste. '
              'De wind uit het zuidwesten kostte je op de terugweg zo\'n 8 seconden per km. '
              'Deze run past goed in je opbouw van deze week. Tip: houd je volgende rustige run echt rustig, onder 145 hartslag.'
          : null,
    ));
  }
  return out;
}();

final Map<String, dynamic> _streams = () {
  final t = <double>[], d = <double>[], hr = <double>[], alt = <double>[];
  for (var i = 0; i <= 300; i++) {
    t.add(i * 10.0);
    d.add(i * 10.0 * (1000 / 315) * (1 + 0.04 * math.sin(i / 20)));
    hr.add(130 + 20 * (i / 300) + 5 * math.sin(i / 9));
    alt.add(8 + 6 * math.sin(i / 40));
  }
  return <String, dynamic>{'t': t, 'd': d, 'hr': hr, 'alt': alt};
}();

final _forecast = Forecast(
  latitude: _home.lat,
  longitude: _home.lon,
  hours: [
    for (var h = 0; h < 48; h++)
      () {
        final t = DateTime(_now.year, _now.month, _now.day, _now.hour).add(Duration(hours: h));
        // Weer ten opzichte van nu (niet van de klok), zodat Vandaag er altijd hetzelfde uitziet:
        // nu droog maar winderig, over ±2 uur windstil en zacht (= "Later lopen"), over 6–8 uur buien.
        final k = h;
        final temp = 12 + 3 * math.sin((k - 1) / 24 * 2 * math.pi);
        final rain = k >= 6 && k <= 8;
        return HourWeather(
          time: t,
          temperature: temp,
          feelsLike: temp - (k < 2 ? 4 : 1),
          humidity: 72 + 8 * math.cos(k / 24 * 2 * math.pi),
          precipitationProbability: rain ? 65 : 10,
          precipitation: rain ? 0.8 : 0,
          windSpeed: k < 2 ? 27 : (k <= 4 ? 8 : 14),
          windDirection: 225,
          windGusts: k < 2 ? 45 : 20,
          uvIndex: 2,
          weatherCode: rain ? 61 : 2,
          isDay: t.hour > 7 && t.hour < 19,
        );
      }(),
  ],
);

final _plan = buildPlan(
  PlanSetup(
    goalMeters: 10000,
    raceDate: _now.add(const Duration(days: 52)),
    runDays: [1, 3, 4, 6, 7],
    longRunDay: 7,
    currentWeeklyKm: 28,
    thresholdPace: 290,
    goalTimeSeconds: 2880,
  ),
  _now.subtract(const Duration(days: 21)),
);

final _coach = [
  CoachMessage(
      role: 'user',
      content: 'Over drie weken loop ik de Halve van Amsterdam. Wat moet ik de laatste 3 weken doen? Mijn doel is onder de 1:55.',
      createdAt: _now.subtract(const Duration(minutes: 9))),
  CoachMessage(
      role: 'assistant',
      content: 'Goed nieuws: je bent er klaar voor. De laatste 6 weken liep je gemiddeld 34 km per week, je langste duurloop was 18,2 km '
          'en je 10 km in oktober (52:10) voorspelt een halve rond **1:54**. Nu gaat het om fris aan de start staan.\n\n'
          '## Week 1 – laatste zware week (± 36 km)\n'
          '- Di: 8 km met 5 × 1 km op **5:15/km**, 2 min dribbel ertussen\n'
          '- Do: 7 km rustig (6:00/km), Vondelpark\n'
          '- Za: 5 km heel rustig + 4 versnellingen\n'
          '- Zo: **16 km** langs de Amstel, laatste 4 km op wedstrijdtempo (5:25/km)\n\n'
          '## Week 2 – afbouwen (± 26 km)\n'
          '- Di: 7 km met 3 × 2 km op **5:25/km**\n'
          '- Do: 6 km rustig\n'
          '- Zo: **12 km** rustig, de laatste 2 km op wedstrijdtempo\n\n'
          '## Week 3 – wedstrijdweek (± 14 km + de halve)\n'
          '- Di: 5 km met 3 × 1 km op 5:25/km\n'
          '- Do: 4 km rustig + 3 korte versnellingen\n'
          '- Za: 15 min dribbelen, of rust\n'
          '- Zo: **de Halve**, start op 5:30/km en versnel na km 15\n\n'
          '## Tips\n'
          '- Eet de laatste 2 dagen wat meer koolhydraten en drink goed.\n'
          '- Test je wedstrijdschoenen en ontbijt op de lange duurloop.\n'
          '- Kadans kijkt die ochtend naar wind op het parcours: bij tegenwind langs de Amstel start je 5 s/km rustiger.\n\n'
          'Voel je je moe of zwaar in week 1? Laat dan de intervallen vallen en loop alleen rustig. Fris aan de start wint het altijd van een extra training.',
      createdAt: _now.subtract(const Duration(minutes: 8))),
];

List<Override> _overrides({bool emptyPlan = false, bool newUser = false, bool wornShoe = false, bool notInCommunity = false}) => [
      supabaseProvider.overrideWithValue(SupabaseClient('https://voorbeeld.supabase.co', 'anon', authOptions: const AuthClientOptions(autoRefreshToken: false))),
      currentUserProvider.overrideWithValue(null),
      profileProvider.overrideWith((ref) => Profile(id: 'u', firstName: 'Sem', homeLatitude: _home.lat, homeLongitude: _home.lon)),
      activitiesProvider.overrideWith((ref) => newUser ? const <Activity>[] : _runs),
      routesProvider.overrideWith((ref) => newUser ? const <RunRoute>[] : _routes),
      planProvider.overrideWith((ref) => emptyPlan || newUser ? const <PlanSession>[] : _plan),
      shoesProvider.overrideWith((ref) => newUser
          ? const <Shoe>[]
          : wornShoe
              ? [Shoe(id: 's1', name: 'Novablast 4', isDefault: true, startKm: 662, limitKm: 700, createdAt: DateTime(2100)), Shoe(id: 's2', name: 'Endorphin Speed')]
              : [Shoe(id: 's1', name: 'Novablast 4', isDefault: true), Shoe(id: 's2', name: 'Endorphin Speed')]),
      racesProvider.overrideWith((ref) => newUser ? const <RaceEvent>[] : [RaceEvent(id: 'w1', name: 'Singelloop', raceDate: _now.add(const Duration(days: 38)), distanceMeters: 10000, goalTimeSeconds: 2880)]),
      coachMessagesProvider.overrideWith((ref) => newUser ? const <CoachMessage>[] : _coach),
      forecastProvider.overrideWith((ref) => _forecast),
      welcomeMomentProvider.overrideWith((ref) async => welcomeMoment(_forecast)),
      weekForecastProvider.overrideWith((ref) => _forecast),
      weatherLocationProvider.overrideWith((ref) => Coordinates(_home.lat, _home.lon, 'je locatie')),
      rainNowcastProvider.overrideWith((ref) => null),
      airQualityProvider.overrideWith((ref) => const <AirQuality>[]),
      availabilityProvider.overrideWith((ref) => Availability.always),
      bodySignalsProvider.overrideWith((ref) => const BodySignals(
          sleepHours: 6.4, sleepAvgHours: 7.4, restingHr: 52, restingHrBaseline: 50, hrv: 58, hrvBaseline: 62)),
      healthStatusProvider.overrideWith((ref) => HealthStatus.connected),
      stravaConnectionProvider.overrideWith((ref) => null),
      monthlyGoalProvider.overrideWith((ref) => 120.0),
      activityStreamsProvider(_runs.first.id!).overrideWith((ref) => _streams),
      routeDetailProvider('r1').overrideWith((ref) => _routes.first),
      luxeAccessProvider.overrideWith((ref) => false),
      for (final r in _routes) posterMapProvider(r.polyline).overrideWith((ref) => _fakeMap(r.polyline)),
      shoeShopProvider.overrideWith((ref) => const ShoeShop(
          name: 'Hardloopwinkel', urlTemplate: 'https://winkel.example/zoek?q={q}', isPartner: true)),
      stravaRoutesProvider.overrideWith((ref) => StravaRouteList(
            canSeePrivate: false,
            cyclingSkipped: 3,
            routes: [
              for (final (i, r) in _routes.indexed)
                StravaRouteSummary(
                  id: '${3400000000000000000 + i}',
                  name: i == 0 ? r.name : '${r.name} (Strava)',
                  distanceMeters: r.distanceMeters,
                  elevationGainMeters: r.elevationGainMeters,
                  summaryPolyline: r.polyline,
                  starred: i == 1,
                  isPrivate: i == 2,
                ),
            ],
          )),
      joinedChallengesProvider.overrideWith(_FakeJoined.new),
      communityFeedServiceProvider.overrideWithValue(_FakeFeed()),
      socialServiceProvider.overrideWithValue(_FakeSocial()),
      raceCalendarProvider.overrideWith((ref) => RaceCalendarState(_sampleRaces(), 52.14, 5.59, 'Barneveld')),
      clubEventsProvider.overrideWith((ref) {
        final d = DateTime.now();
        DateTime at(int days, int h, [int m = 0]) => DateTime(d.year, d.month, d.day + days, h, m);
        return ClubEventsState([
          ClubEvent(title: 'Rondje SSS – Koewei', start: at(1, 19, 30), source: ClubEventSource.calendar, from: 'SSS Barneveld', location: 'Sportpark Norschoten'),
          ClubEvent(title: 'Zondagse duurloop', start: at(4, 9), source: ClubEventSource.group, from: 'Lopers Barneveld', location: 'Kerkplein', going: 7, distanceKm: 14, groupId: 1),
          ClubEvent(title: 'Veluweloop', start: at(12, 0), allDay: true, source: ClubEventSource.calendar, from: 'SSS Barneveld', location: 'Garderen'),
        ], const {}, const []);
      }),
      followRequestCountProvider.overrideWith((ref) async => notInCommunity ? 0 : 2),
      myShareProvider.overrideWith((ref, id) async => null),
      communityStatusProvider.overrideWith((ref) async => notInCommunity
          ? const CommunityStatus(joined: false)
          : const CommunityStatus(joined: true, nickname: 'Sem uit Amsterdam', friendCode: 'K7QX2M', boards: [
              BoardInfo(key: 'km-2026-11', title: 'Kilometers in november', unit: 'km'),
              BoardInfo(key: 'climb-2026-11', title: 'Hoogtemeters in november', unit: 'm'),
              BoardInfo(key: 'advent-2026', title: 'Adventsloop (dagen op rij)', unit: 'dagen'),
            ])),
      communityBoardProvider.overrideWith((ref, arg) async => const BoardResult(total: 214, rows: [
            BoardRow(rank: 1, nickname: 'Lotte loopt', value: 182.4, friend: true),
            BoardRow(rank: 2, nickname: 'MarathonMark', value: 167.9),
            BoardRow(rank: 3, nickname: 'Anouk_rent', value: 151.2),
            BoardRow(rank: 4, nickname: 'Pieter V.', value: 139.0, friend: true),
            BoardRow(rank: 5, nickname: 'Sem uit Amsterdam', value: 126.7, me: true),
            BoardRow(rank: 6, nickname: 'Dijkloper', value: 118.3),
            BoardRow(rank: 6, nickname: 'Fenna', value: 118.3),
            BoardRow(rank: 8, nickname: 'een_heel_lange_bijnaam_x', value: 97.5),
          ], mine: BoardRow(rank: 5, nickname: 'Sem uit Amsterdam', value: 126.7, me: true))),
      posterProductsProvider.overrideWith((ref) => const [
            PosterProduct(id: '30x40', label: '30 × 40 cm', widthMm: 300, heightMm: 400, priceCents: 2495, description: 'Mat posterpapier, 200 g/m²'),
            PosterProduct(id: '50x70', label: '50 × 70 cm', widthMm: 500, heightMm: 700, priceCents: 3495, description: 'Mat posterpapier, 200 g/m²'),
          ]),
    ];

/// Twee uitdagingen van deze maand, zodat de voortgang op Vandaag, tijdens de run en in het overzicht te zien is.
class _FakeJoined extends JoinedChallenges {
  @override
  List<Challenge> build() => [
        for (final c in availableChallenges(DateTime.now(), suggestedMonthKm: 90))
          if (c.kind == ChallengeKind.distance || c.kind == ChallengeKind.runs) c,
      ].take(2).toList();
}

Future<void> _shot(WidgetTester tester, String name, Widget screen,
    {double height = 2400, bool nav = false, void Function()? after, Future<void> Function(WidgetTester)? act, bool images = false, double textScale = 1, bool emptyPlan = false, bool newUser = false, bool wornShoe = false, bool notInCommunity = false, bool dark = false, int navIndex = 0, List<Override> extra = const []}) async {
  tester.view.physicalSize = Size(_w * 2, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [..._overrides(emptyPlan: emptyPlan, newUser: newUser, wornShoe: wornShoe, notInCommunity: notInCommunity), ...extra],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Zelfde donkere ondergrond als de app (anders kleuren doorzichtige schermen vreemd in de PNG).
      builder: (context, child) => ColoredBox(
        color: RwColors.background,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
      home: nav ? _FakeShell(index: navIndex, child: screen) : screen,
    ),
  ));
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  if (images) await _letImagesLoad(tester);
  if (after != null) {
    after();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }
  if (act != null) {
    await act(tester);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }
  if (images) await _letImagesLoad(tester);
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
  // Timers en animaties opruimen.
  await tester.pumpWidget(const SizedBox());
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(minutes: 2));
  }
}

/// Foto's en kaarttegels laden echt (buiten de nep-klok van de test), daarna één frame tekenen.
Future<void> _letImagesLoad(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final img = e.widget as Image;
      await precacheImage(img.image, e).timeout(const Duration(seconds: 3), onTimeout: () {});
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

/// Zelfde onderbalk als de echte app (zonder router).
class _FakeShell extends StatelessWidget {
  const _FakeShell({required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: child,
        bottomNavigationBar: GlassNavBar(
          selectedIndex: index,
          onSelected: (_) {},
          destinations: homeDestinations(),
        ),
      );
}

void main() {
  setUpAll(() async {
    // Geluid bestaat niet in de test: de speler meldt zich pas na een schermtest en liet dan een ander scherm falen.
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final c in ['xyz.luan/audioplayers.global', 'xyz.luan/audioplayers.global/events']) {
      messenger.setMockMethodCallHandler(MethodChannel(c), (_) async => null);
    }
    // Elke speler krijgt zijn eigen kanaal; dat bestaat pas als hij gemaakt wordt.
    messenger.setMockMethodCallHandler(const MethodChannel('xyz.luan/audioplayers'), (call) async {
      if (call.method == 'create') {
        messenger.setMockMethodCallHandler(MethodChannel('xyz.luan/audioplayers/events/${(call.arguments as Map)['playerId']}'), (_) async => null);
      }
      return null;
    });
    // Uitlegballonnen voor nieuwe gebruikers als gezien markeren: de schermen zoals je ze normaal ziet
    // (en zo ook bruikbaar voor de Play Store).
    SharedPreferences.setMockInitialValues({
      for (final id in ['today', 'runs', 'routes', 'coach']) 'tip_seen_$id': true,
    });
    await initializeDateFormatting('nl_NL');
    await initializeDateFormatting('nl');
    Intl.defaultLocale = 'nl_NL';
    await _loadFonts();
    debugMapTiles = _DiskTiles();
    // Looppaden-laag: de testroutes als paden (zonder Overpass).
    debugRunPaths = [
      for (final (i, r) in _routes.indexed) RunPath(i.isEven ? RunPathKind.foot : RunPathKind.trail, decodePolyline(r.polyline)),
    ];
  });

  // Vóór de start: kaart met je positie en de GPS-status.
  RecorderView startView() => RecorderView(gpsAccuracy: 4, position: decodePolyline(_routes.first.polyline).first);

  // Donkere weergave (Zand avond) van de belangrijkste schermen.
  testWidgets('28a schema op maat vragen', (t) => _shot(t, '28a_schema_op_maat_vragen', const CustomPlanScreen(), height: 1400));
  testWidgets('28b schema op maat', (t) => _shot(t, '28b_schema_op_maat', CustomPlanScreen(
        debugWishes: PlanWishes(goal: PlanGoal.halve, raceDate: DateTime.now().add(const Duration(days: 98)), raceName: 'Halve van Egmond',
            weeklyKm: 24, longestKm: 12, runDays: const [2, 4, 7], strengthPerWeek: 2, goalTimeSeconds: 6900, testRace: true),
      ), height: 3600));
  testWidgets('60 donker vandaag', (t) => _shot(t, '60_donker_vandaag', images: true, const DashboardScreen(), height: 2600, nav: true, dark: true));
  testWidgets('61 donker runs', (t) => _shot(t, '61_donker_runs', const ActivitiesScreen(), height: 1800, dark: true));
  testWidgets('62 donker run detail', (t) => _shot(t, '62_donker_run_detail', images: true, ActivityDetailScreen(activityId: _runs.first.id!), height: 3200, dark: true));
  testWidgets('63 donker routes', (t) => _shot(t, '63_donker_routes', const RoutesScreen(), height: 1600, dark: true));
  testWidgets('64 donker ik', (t) => _shot(t, '64_donker_ik', const ProfileScreen(), height: 2600, dark: true));
  testWidgets('65 donker opnemen', (t) => _shot(t, '65_donker_opnemen', images: true, const RecordRunScreen(), height: 915, dark: true, after: () => RunRecorderService.instance.view.value = startView()));
  testWidgets('66 donker coach', (t) => _shot(t, '66_donker_coach', const CoachScreen(), height: 915, dark: true));
  testWidgets('01 vandaag', (t) => _shot(t, '01_vandaag', images: true, const DashboardScreen(), height: 2600, nav: true));
  testWidgets('01b vandaag boven', (t) => _shot(t, '01b_vandaag_boven', images: true, const DashboardScreen(), height: 915, nav: true));
  testWidgets('02 runs', (t) => _shot(t, '02_runs', const ActivitiesScreen(), height: 1800));
  testWidgets('03 run detail', (t) => _shot(t, '03_run_detail', images: true, ActivityDetailScreen(activityId: _runs.first.id!), height: 3200));
  testWidgets('04 routes', (t) => _shot(t, '04_routes', const RoutesScreen(), height: 1600));
  testWidgets('05 coach', (t) => _shot(t, '05_coach', const CoachScreen(), height: 915));
  testWidgets('06 ik', (t) => _shot(t, '06_ik', const ProfileScreen(), height: 2600));
  testWidgets('70 deze week', (t) => _shot(t, '70_deze_week', const ThisWeekScreen(), height: 2000));
  testWidgets('71 doelen', (t) => _shot(t, '71_doelen', const GoalsScreen(), height: 2600));
  testWidgets('72 vandaag groot', (t) => _shot(t, '72_vandaag_groot_balk', images: true, const DashboardScreen(), height: 915, nav: true, textScale: 1.3));
  testWidgets('07 fitheid', (t) => _shot(t, '07_fitheid', const FitnessScreen(), height: 1800));
  testWidgets('08 badges', (t) => _shot(t, '08_badges', const BadgesScreen(), height: 1900));
  testWidgets('10 opnemen start', (t) => _shot(t, '10_opnemen_start', images: true, const RecordRunScreen(), height: 915, after: () => RunRecorderService.instance.view.value = startView()));
  testWidgets('11 opnemen bezig', (t) => _shot(t, '11_opnemen_bezig', const RecordRunScreen(), height: 915, after: () {
        RunRecorderService.instance.view.value = RecorderView(
          status: RecorderStatus.running,
          distance: 5230,
          movingSeconds: 1652,
          currentPace: 309,
          averagePace: 316,
          km: 5,
          gpsAccuracy: 4,
          heartRate: 152,
          hrStatus: HrStatus.connected,
          followRoute: decodePolyline(_routes.first.polyline),
          routeRemaining: 2970,
          ghostDelta: -12,
          nextTurn: const RouteTurn(meters: 2400, point: LatLng(52.32793, 4.86468), kind: TurnKind.left, angle: -90),
          nextTurnIn: 120,
        );
      }));
  testWidgets('11c opnemen kaart', (t) {
    RecordRunScreen.debugSkipWarmUp = true;
    addTearDown(() => RecordRunScreen.debugSkipWarmUp = false);
    final route = decodePolyline(_routes.first.polyline);
    RecorderView view() => RecorderView(
        status: RecorderStatus.running,
        distance: 5230,
        movingSeconds: 1652,
        currentPace: 309,
        averagePace: 316,
        km: 5,
        gpsAccuracy: 4,
        heartRate: 152,
        hrStatus: HrStatus.connected,
        track: route.sublist(0, (route.length * 0.62).round()),
        position: route[(route.length * 0.62).round() - 1],
        followRoute: route,
        routeRemaining: 3160,
      );
    return _shot(t, '11c_opnemen_kaart', images: true, const RecordRunScreen(), height: 915, after: () {
      RunRecorderService.instance.view.value = view();
    }, act: (t) async {
      await t.drag(find.byType(PageView).first, const Offset(-380, 0));
      await t.pump(const Duration(milliseconds: 300));
      // Zonder GPS in de test zet het kaartscherm een melding; toon de run zoals onderweg.
      RunRecorderService.instance.view.value = view();
    });
  });
  testWidgets('11b afslag nu, groot', (t) => _shot(t, '11b_afslag_groot', const RecordRunScreen(), height: 915, textScale: 1.6, after: () {
        RunRecorderService.instance.view.value = RecorderView(
          status: RecorderStatus.running,
          distance: 5230,
          movingSeconds: 1652,
          currentPace: 309,
          averagePace: 316,
          km: 5,
          gpsAccuracy: 4,
          followRoute: decodePolyline(_routes.first.polyline),
          routeRemaining: 2970,
          nextTurn: const RouteTurn(meters: 2400, point: LatLng(52.32793, 4.86468), kind: TurnKind.sharpRight, angle: 130),
          nextTurnIn: 15,
        );
      }));
  testWidgets('12 route detail', (t) => _shot(t, '12_route_detail', images: true, const RouteDetailScreen(routeId: 'r1'), height: 3000));
  testWidgets('12f vlieg over route', (t) => _shot(t, '12f_vlieg_over', RouteFlyoverScreen(route: _routes.first), height: 915));
  testWidgets('13 inloggen', (t) => _shot(t, '13_inloggen', images: true, const LoginScreen(), height: 915));
  testWidgets('13b welkom', (t) => _shot(t, '13b_welkom', images: true, const WelcomeScreen(), height: 915));
  testWidgets('13c welkom groot', (t) => _shot(t, '13c_welkom_groot', images: true, const WelcomeScreen(), height: 915, textScale: 1.6));
  testWidgets('14 rondleiding', (t) => _shot(t, '14_rondleiding', images: true, const OnboardingScreen(), height: 915));
  testWidgets('14c rondleiding doel', (t) => _shot(t, '14c_rondleiding_doel', const OnboardingScreen(initialPage: 1), height: 915));
  testWidgets('16 privacy', (t) => _shot(t, '16_privacy', const PrivacyScreen(), height: 1600));
  testWidgets('17 shop', (t) => _shot(t, '17_shop', const ShopScreen(), height: 2000));
  testWidgets('18 community', (t) => _shot(t, '18_community', const CommunityFeedScreen(startWithTalk: true), height: 1830));
  testWidgets('18b community met balk', (t) => _shot(t, '18b_community_balk', const CommunityFeedScreen(), height: 915, nav: true, navIndex: 4));
  testWidgets('18c community balk grote letters',
      (t) => _shot(t, '18c_community_balk_groot', const CommunityFeedScreen(), height: 915, nav: true, navIndex: 4, textScale: 1.3));
  testWidgets('18d community runs', (t) => _shot(t, '18d_community_runs', const CommunityFeedScreen(), height: 2000));
  testWidgets('18w wedstrijdkalender', (t) => _shot(t, '18w_wedstrijdkalender', const RaceCalendarScreen(), height: 1400));
  testWidgets('18x wedstrijd detail', (t) => _shot(t, '18x_wedstrijd_detail', RaceDetailScreen(race: _sampleRaces()[1], km: 18.4), height: 915));
  testWidgets('18y wedstrijdkalender donker', (t) => _shot(t, '18y_wedstrijdkalender_donker', const RaceCalendarScreen(), height: 1400, dark: true));
  testWidgets('18e community runs donker', (t) => _shot(t, '18e_donker_community_runs', const CommunityFeedScreen(), height: 2000, dark: true));
  testWidgets('18f lopers', (t) => _shot(t, '18f_lopers', const PeopleScreen(), height: 1400));
  testWidgets('18g profiel', (t) => _shot(t, '18g_profiel', const RunnerProfileScreen(nickname: 'Anne'), height: 1900));
  testWidgets('18h run delen', (t) => _shot(t, '18h_run_delen', Scaffold(body: SafeArea(child: ShareToFeedSheet(activity: _runs.first))), height: 1700));
  testWidgets('18k pauze starten', (t) => _shot(t, '18k_pauze', const Scaffold(body: SafeArea(child: PauseSheet())), height: 1300));
  testWidgets('18l vandaag met pauze', (t) => _shot(t, '18l_vandaag_pauze', images: true, const DashboardScreen(), height: 1400, extra: [
        currentPauseProvider.overrideWithValue(PausePeriod(reason: PauseReason.injury, start: DateTime.now(), end: DateTime.now().add(const Duration(days: 6)))),
      ]));
  testWidgets('18m gps-sprong', (t) => _shot(t, '18m_gps_sprong', GpsSpikeScreen(activity: _spikeRun), height: 1700, extra: [
        activityStreamsProvider('spike1').overrideWith((ref) async => _spikeStreams),
      ]));
  testWidgets('18i lopers groot', (t) => _shot(t, '18i_lopers_groot', const PeopleScreen(), height: 1800, textScale: 1.6));
  testWidgets('18s stappen van de maand', (t) => _shot(t, '18s_stappen_maand', const StepsContestScreen(preview: _stepsSample), height: 1500));
  testWidgets('18t kadans delen', (t) => _shot(t, '18t_kadans_delen', const ShareAppScreen(name: 'Sem'), height: 1500));
  testWidgets('18j profiel groot', (t) => _shot(t, '18j_profiel_groot', const RunnerProfileScreen(nickname: 'Anne'), height: 2400, textScale: 1.6));
  testWidgets('19 strava-archief', (t) => _shot(t, '19_strava_archief', const StravaArchiveScreen(), height: 1900));
  testWidgets('14d rondleiding wanneer', (t) => _shot(t, '14d_rondleiding_wanneer', const OnboardingScreen(initialPage: 2), height: 915));
  testWidgets('14e rondleiding stem', (t) => _shot(t, '14e_rondleiding_stem', const OnboardingScreen(initialPage: 3), height: 915));
  testWidgets('14f rondleiding advies', (t) => _shot(t, '14f_rondleiding_advies', images: true, const OnboardingScreen(initialPage: 4), height: 915));
  testWidgets('14g rondleiding ledenkaart', (t) => _shot(t, '14g_rondleiding_ledenkaart', images: true, const OnboardingScreen(initialPage: 5), height: 915));
  testWidgets('15 na je run', (t) {
    final st = RunStreams.fromJson(_streams)!;
    return _shot(
        t,
        '15_na_je_run',
        RunSummaryScreen(
          activity: _runs.first,
          streams: st,
          efforts: bestEfforts(st),
          previousBest: const {1000: (seconds: 999.0, activityId: 'x')},
          badges: bd.computeBadges(_runs).where((b) => b.earned).take(2).toList(),
          batteryUsedPct: 9,
          autoCelebrate: false,
        ),
        height: 2600);
  });
  testWidgets('15b record feest', (t) => _shot(
      t,
      '15b_record_feest',
      RecordCelebrationScreen(
        date: DateTime(2026, 11, 6),
        records: const [
          (label: '5 km', meters: 5000, seconds: 1412, previous: 1449),
          (label: '1 km', meters: 1000, seconds: 262, previous: 270),
        ],
      ),
      height: 1900));
  testWidgets('20 groot vandaag', (t) => _shot(t, '20_groot_vandaag', images: true, const DashboardScreen(), height: 3200, nav: true, textScale: 1.6));
  testWidgets('21 groot opnemen', (t) => _shot(t, '21_groot_opnemen', const RecordRunScreen(), height: 915, textScale: 1.6, after: () {
        RunRecorderService.instance.view.value = RecorderView(
          status: RecorderStatus.running,
          distance: 15230,
          movingSeconds: 5652,
          currentPace: 309,
          averagePace: 316,
          km: 15,
          gpsAccuracy: 4,
          heartRate: 152,
          hrStatus: HrStatus.connected,
        );
      }));
  testWidgets('22 groot runs', (t) => _shot(t, '22_groot_runs', const ActivitiesScreen(), height: 1600, textScale: 1.6));
  testWidgets('23 schema kiezen', (t) => _shot(t, '23_schema_kiezen', const TrainingPlanScreen(), height: 1900, emptyPlan: true));
  testWidgets('24 briefing', (t) => _shot(t, '24_briefing', const _OpenBriefing(), height: 1100));
  testWidgets('25 loopband', (t) => _shot(t, '25_loopband', const RecordRunScreen(), height: 915, after: () {
        RunRecorderService.instance.view.value = RecorderView(
          status: RecorderStatus.running,
          distance: 4120,
          movingSeconds: 1236,
          km: 4,
          indoor: true,
          treadmillKmh: 12,
          heartRate: 148,
          hrStatus: HrStatus.connected,
        );
      }));
  testWidgets('26 kracht', (t) => _shot(t, '26_kracht', const StrengthScreen(), height: 3400));
  testWidgets('27 kracht bezig', (t) => _shot(t, '27_kracht_bezig', RoutinePlayerScreen(routine: Routine.all[1]), height: 915));
  testWidgets('27b oefenfiguren', (t) => _shot(t, '27b_oefenfiguren', const _ExerciseGallery(), height: 1500));
  testWidgets('28 jaarverhaal', (t) => _shot(t, '28_jaarverhaal', YearStoryScreen(year: _now.year), height: 915));
  testWidgets('29 premium', (t) => _shot(t, '29_premium', const PaywallScreen(), height: 1300));
  // Nieuwe gebruiker: nog geen runs, routes, schema of coachgesprek. Zo ziet de eerste indruk eruit.
  testWidgets('40 nieuw vandaag', (t) => _shot(t, '40_nieuw_vandaag', images: true, const DashboardScreen(), height: 2400, nav: true, newUser: true));
  testWidgets('41 nieuw runs', (t) => _shot(t, '41_nieuw_runs', const ActivitiesScreen(), height: 1400, newUser: true));
  testWidgets('42 nieuw routes', (t) => _shot(t, '42_nieuw_routes', const RoutesScreen(), height: 1400, newUser: true));
  testWidgets('43 nieuw coach', (t) => _shot(t, '43_nieuw_coach', const CoachScreen(), height: 915, newUser: true));
  testWidgets('44 schoenen aan vervanging toe', (t) => _shot(t, '44_schoenen', const ShoesScreen(), height: 1400, wornShoe: true));
  testWidgets('45 luxe posters', (t) {
    final r = _routes.first;
    final data = PosterData(
      title: r.name,
      subtitle: 'Amsterdam · oktober 2026',
      polyline: r.polyline,
      distanceMeters: r.distanceMeters,
      elevationGainMeters: r.elevationGainMeters,
      timesRun: 19,
      fastestSeconds: 2652,
      mapLines: _fakeMap(r.polyline),
      elevation: r.elevationProfile,
      startLat: r.startLatitude,
      startLon: r.startLongitude,
    );
    return _shot(
        t,
        '45_luxe_posters',
        Scaffold(
          body: GridView.count(
            padding: const EdgeInsets.all(12),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 4 / 5,
            children: [for (final st in PosterStyle.values) RoutePosterArt(data: data, style: st)],
          ),
        ),
        height: 1900);
  });
  testWidgets('45b poster maken', (t) => _shot(t, '45b_poster_maken', RoutePosterScreen(route: _routes.first, timesRun: 19, fastestSeconds: 2652), height: 915));
  testWidgets('46 gouden deelkaart', (t) => _shot(
      t, '46_gouden_deelkaart', Scaffold(body: Center(child: RunShareCard(activity: _runs.first, route: _routes.first, gold: true, badges: const ['Record 5 km']))),
      height: 700));
  testWidgets('47 poster bestellen', (t) {
    final r = _routes.first;
    return _shot(
        t,
        '47_poster_bestellen',
        PosterOrderScreen(
          data: PosterData(title: r.name, polyline: r.polyline, distanceMeters: r.distanceMeters, elevationGainMeters: r.elevationGainMeters, timesRun: 19),
          style: PosterStyle.goud,
        ),
        height: 2200);
  });
  testWidgets('48 strava oude runs', (t) => _shot(t, '48_strava_oude_runs', const StravaHistoryScreen(), height: 1200));
  testWidgets('49 strava routes', (t) => _shot(t, '49_strava_routes', const StravaRoutesScreen(), height: 1200));
  testWidgets('50 uitdagingen', (t) => _shot(t, '50_uitdagingen', const ChallengesScreen(), height: 2200));
  testWidgets('51 samen ranglijst', (t) => _shot(t, '51_samen_ranglijst', const CommunityScreen(refreshOnOpen: false), height: 1500));
  testWidgets('52 samen meedoen', (t) => _shot(t, '52_samen_meedoen', const CommunityScreen(refreshOnOpen: false), height: 1300, notInCommunity: true));
  testWidgets('53 groot samen', (t) => _shot(t, '53_groot_samen', const CommunityScreen(refreshOnOpen: false), height: 2400, textScale: 1.6));
  // Grote letters (160%): valt er iets uit beeld, dan faalt de stap 'Uit beeld-controle' in screens.yml.
  testWidgets('30 groot opnemen start', (t) {
    // Vorige tests laten een lopende run achter; voor het startscherm terug naar stilstand.
    RunRecorderService.instance.view.value = const RecorderView();
    return _shot(t, '30_groot_opnemen_start', const RecordRunScreen(), height: 915, textScale: 1.6);
  });
  testWidgets('31 groot run detail', (t) => _shot(t, '31_groot_run_detail', images: true, ActivityDetailScreen(activityId: _runs.first.id!), height: 3800, textScale: 1.6));
  testWidgets('32 groot routes', (t) => _shot(t, '32_groot_routes', const RoutesScreen(), height: 1900, textScale: 1.6));
  testWidgets('33 groot coach', (t) => _shot(t, '33_groot_coach', const CoachScreen(), height: 915, textScale: 1.6));
  testWidgets('34 groot ik', (t) => _shot(t, '34_groot_ik', const ProfileScreen(), height: 3200, textScale: 1.6));
  testWidgets('09 schema', (t) => _shot(t, '09_schema', const TrainingPlanScreen(), height: 1800));
}

/// Opent de briefing van de eerstvolgende training (voor de schermafbeelding).
class _OpenBriefing extends StatefulWidget {
  const _OpenBriefing();

  @override
  State<_OpenBriefing> createState() => _OpenBriefingState();
}

class _OpenBriefingState extends State<_OpenBriefing> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final next = _plan.firstWhere((s) => s.kind == SessionKind.long && !s.date.isBefore(_now));
      showSessionBriefing(context, next, readinessScore: 57);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(body: SizedBox.expand());
}

/// Voorbeeldberichten voor de schermafbeelding van Community.
class _FakeFeed implements CommunityFeedService {
  static final _now = DateTime.now();
  @override
  Future<List<CommunityPost>> feed({String? topic, int? before}) async => before != null
      ? const []
      : [
          CommunityPost(id: 3, topic: 'afspreken', body: 'Wie loopt zaterdagochtend 10 km mee rond het Kootwijkerzand? Rustig tempo, rond 6:00/km.', createdAt: _now.subtract(const Duration(minutes: 25)), nickname: 'Anne', likes: 4, comments: 2),
          CommunityPost(id: 2, topic: 'spullen', body: 'Welke schoen raden jullie aan voor modderige bospaden? Mijn Novablast glijdt alle kanten op.', createdAt: _now.subtract(const Duration(hours: 3)), nickname: 'Sem', likes: 2, comments: 5, liked: true, mine: true, canDelete: true),
          CommunityPost(id: 1, topic: 'beginners', body: 'Vandaag voor het eerst 5 km zonder te wandelen! Het beste moment van Kadans klopte precies: droog en bijna geen wind.', createdAt: _now.subtract(const Duration(days: 1)), nickname: 'Loper Lisa', likes: 12, comments: 3),
        ];
  @override
  Future<List<CommunityComment>> comments(int postId) async => const [];
  @override
  Future<bool> rulesAccepted() async => true;
  @override
  Future<void> acceptRules() async {}
  @override
  Future<void> post(String topic, String body) async {}
  @override
  Future<void> comment(int postId, String body) async {}
  @override
  Future<bool> like(int postId) async => true;
  @override
  Future<void> report(String kind, int id, String reason) async {}
  @override
  Future<void> delete(String kind, int id) async {}
  @override
  Future<void> block(String nickname) async {}
}


/// Voorbeeldruns en lopers voor de schermafbeeldingen van volgen en runs delen.
class _FakeSocial implements SocialService {
  static final _now = DateTime.now();
  static String? _map(int i) => privacyTrimmedPolyline(_routes[i % _routes.length].polyline, meters: 200);

  static List<SharedRun> _sample() => [
        SharedRun(id: 5, nickname: 'Anne', title: 'Zondagse duurloop langs de Amstel', runDate: _now, distanceMeters: 13620, movingTimeSeconds: 5520, paceSecondsPerKm: 362, elevationGainMeters: 64, polyline: _map(0), createdAt: _now.subtract(const Duration(minutes: 40)), kudos: 7, comments: 2, kudoed: true),
        SharedRun(id: 4, nickname: 'Sem uit Amsterdam', title: 'Ochtendloopje 8,2 km', runDate: _now.subtract(const Duration(days: 1)), distanceMeters: 8210, movingTimeSeconds: 2470, paceSecondsPerKm: 301, elevationGainMeters: 21, polyline: _map(1), visibility: ShareVisibility.everyone, createdAt: _now.subtract(const Duration(hours: 20)), kudos: 3, comments: 1, mine: true, canDelete: true),
        SharedRun(id: 3, nickname: 'Loper Lisa', title: 'Eerste 5 km zonder wandelen!', runDate: _now.subtract(const Duration(days: 2)), distanceMeters: 5020, movingTimeSeconds: 2010, paceSecondsPerKm: 400, createdAt: _now.subtract(const Duration(days: 2)), kudos: 21, comments: 9),
      ];

  @override
  Future<List<SharedRun>> feed({bool everyone = false, String? nickname, int? before}) async {
    if (before != null) return const [];
    final all = _sample();
    return nickname == null ? all : all.where((r) => r.nickname == nickname).toList();
  }

  @override
  Future<SocialSettings> settings() async => const SocialSettings(nickname: 'Sem uit Amsterdam', approveFollowers: true, requests: 2);

  @override
  Future<List<RunnerItem>> people(String kind) async => switch (kind) {
        'requests' => const [RunnerItem(nickname: 'MarathonMark'), RunnerItem(nickname: 'een_heel_lange_bijnaam_x')],
        'followers' => const [RunnerItem(nickname: 'Anne', state: FollowState.accepted, followsMe: true), RunnerItem(nickname: 'Dijkloper', followsMe: true)],
        _ => const [RunnerItem(nickname: 'Anne', state: FollowState.accepted, followsMe: true), RunnerItem(nickname: 'Loper Lisa', state: FollowState.accepted)],
      };

  @override
  Future<List<RunnerItem>> search(String query) async => const [];

  @override
  Future<ProfileExtra> profileExtra(String nickname) async => ProfileExtra(
        bio: 'Loop elke zondag langs de Amstel. Op weg naar mijn eerste halve marathon.',
        homeArea: 'Amsterdam-Zuid',
        favDistance: 'half',
        memberSince: DateTime(2026, 3, 1),
        yearKm: 812,
        monthKm: 64.3,
        monthSteps: 184230,
      );

  @override
  Future<List<StepEntry>> stepsBoard(String scope, {int? groupId, DateTime? month}) async => _stepsSample;

  @override
  Future<RunnerProfile> profile(String nickname) async =>
      RunnerProfile(nickname: nickname, followers: 38, following: 41, runs: 1, state: FollowState.accepted, followsMe: true, approveFollowers: true);

  @override
  Future<MyShare?> shareOf(String activityId) async => null;

  @override
  Future<bool> kudo(int shareId) async => true;

  @override
  Future<List<String>> kudosOf(int shareId) async => const ['Anne', 'Loper Lisa'];

  @override
  Future<List<CommunityComment>> comments(int shareId) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}


/// Run met twee GPS-sprongen, voor de schermafbeelding van het herstelscherm.
final Map<String, dynamic> _spikeStreams = () {
  final route = decodePolyline(_routes.first.polyline);
  final ll = <List<double>>[];
  final t = <double>[];
  final d = <double>[];
  var dist = 0.0;
  LatLng? prev;
  // Elke seconde ~3 m langs de route; twee punten flink ernaast.
  var seg = 0;
  var along = 0.0;
  for (var s = 0; s < 1500 && seg < route.length - 1; s++) {
    final a = route[seg], b = route[seg + 1];
    final len = distanceMeters(a, b);
    final f = len <= 0 ? 0.0 : (along / len).clamp(0.0, 1.0);
    var p = LatLng(a.lat + (b.lat - a.lat) * f, a.lon + (b.lon - a.lon) * f);
    if (s == 300) p = LatLng(p.lat + 0.0025, p.lon);
    if (s == 900) p = LatLng(p.lat, p.lon - 0.004);
    if (prev != null) dist += distanceMeters(prev, p);
    prev = p;
    t.add(s.toDouble());
    d.add(double.parse(dist.toStringAsFixed(1)));
    ll.add([p.lat, p.lon]);
    along += 3;
    while (seg < route.length - 1 && along > distanceMeters(route[seg], route[seg + 1])) {
      along -= distanceMeters(route[seg], route[seg + 1]);
      seg++;
    }
  }
  return {'t': t, 'd': d, 'll': ll};
}();

final Activity _spikeRun = Activity(
  id: 'spike1',
  startedAt: DateTime.now().subtract(const Duration(hours: 3)),
  distanceMeters: (_spikeStreams['d'] as List).last as double,
  movingTimeSeconds: (_spikeStreams['t'] as List).length - 1,
  source: 'runwise',
  trackPolyline: encodePolyline([for (final p in (_spikeStreams['ll'] as List)) LatLng((p as List)[0] as double, p[1] as double)]),
);


/// Alle oefenhoudingen naast elkaar (op hun uiterste stand), om het podium-figuur te beoordelen.
class _ExerciseGallery extends StatelessWidget {
  const _ExerciseGallery();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(8),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.2,
          children: [
            for (final (m, p) in const [
              (Motion.squat, 0.5), (Motion.lunge, 0.5), (Motion.calfRaise, 0.5), (Motion.bridge, 0.5),
              (Motion.plank, 0.2), (Motion.dog, 0.5), (Motion.birdDog, 0.5), (Motion.highKnees, 0.25),
              (Motion.jog, 0.25), (Motion.wallStretch, 0.5), (Motion.legSwing, 0.25), (Motion.armCircles, 0.4),
              (Motion.balance, 0.3), (Motion.jacks, 0.5), (Motion.fold, 0.5), (Motion.rest, 0.3),
            ])
              ClipRRect(borderRadius: BorderRadius.circular(20), child: CustomPaint(painter: ExercisePainter(motion: m, phase: p))),
          ],
        ),
      );
}

const _stepsSample = [
  StepEntry(nickname: 'Anne', isMe: false, steps: 241870, rank: 1),
  StepEntry(nickname: 'Sem uit Amsterdam', isMe: true, steps: 198400, rank: 2),
  StepEntry(nickname: 'Dijkloper', isMe: false, steps: 150220, rank: 3),
  StepEntry(nickname: 'Loper Lisa', isMe: false, steps: 96010, rank: 4),
];


List<RaceListing> _sampleRaces() {
  final d = DateTime.now();
  RaceListing r(String name, int days, String kind, String status, String place, double lat, double lon) => RaceListing.fromRow({
        'key': name,
        'name': name,
        'race_date': DateTime(d.year, d.month, d.day + days).toIso8601String().substring(0, 10),
        'kind': kind,
        'status': status,
        'source_url': 'https://zoek.officielebekendmakingen.nl/gmb-2026-1.html',
        'municipality': place,
        'lat': lat,
        'lon': lon,
      })!;
  return [
    r('Amersfoort Night Run', 3, 'loop', 'verleend', 'Amersfoort', 52.155, 5.387),
    r('Veluwse Ultra Trail', 12, 'trail', 'aangevraagd', 'Ermelo', 52.30, 5.62),
    r('Santa Run Leienplein', 40, 'loop', 'verleend', 'Apeldoorn', 52.211, 5.969),
    r('Halve Marathon Ede', 75, 'halve', 'melding', 'Ede', 52.04, 5.67),
  ];
}
