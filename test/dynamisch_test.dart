import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runwise/data/models/models.dart';
import 'package:runwise/domain/log_kpis.dart';
import 'package:runwise/domain/run_streams.dart';
import 'package:runwise/domain/similar_weather.dart';
import 'package:runwise/domain/start_time_scoring.dart';
import 'package:runwise/features/activities/run_chart.dart';
import 'package:runwise/features/activities/zones_donut.dart';
import 'package:runwise/features/dashboard/hour_bars.dart';
import 'package:runwise/features/dashboard/live_countdown.dart';

Activity _run(DateTime at, {double km = 5, int sec = 1500, double? temp, double? wind, int? hr, int? feel}) => Activity(
      startedAt: at,
      distanceMeters: km * 1000,
      movingTimeSeconds: sec,
      source: 'runwise',
      temperatureCelsius: temp,
      windSpeedKmh: wind,
      averageHeartRate: hr,
      feel: feel,
    );

void main() {
  group('zo liep je bij dit weer', () {
    final w = HourWeather(time: DateTime(2026, 12, 2, 16), temperature: 11, feelsLike: 10, windSpeed: 12);

    test('alleen runs bij ongeveer dit weer, nieuwste eerst, kort rondje telt niet', () {
      final runs = [
        _run(DateTime(2026, 11, 1), temp: 9, wind: 10),
        _run(DateTime(2026, 11, 20), temp: 12, wind: 15),
        _run(DateTime(2026, 11, 10), temp: 20, wind: 10), // te warm
        _run(DateTime(2026, 11, 15), temp: 10, wind: 40), // te veel wind
        _run(DateTime(2026, 11, 25), km: 2, temp: 10), // te kort
        _run(DateTime(2026, 11, 26)), // geen weer bekend
      ];
      final out = similarWeatherRuns(runs, w);
      expect(out.map((r) => r.activity.startedAt.day), [20, 1]);
      expect(out.first.paceSecPerKm, 300);
      expect(expectedPace(out), 300);
    });

    test('één run is te weinig voor een verwachting', () {
      expect(expectedPace(similarWeatherRuns([_run(DateTime(2026, 11, 1), temp: 10)], w)), isNull);
    });
  });

  group('cijfervakken in het Logboek', () {
    final now = DateTime(2026, 12, 2, 12);

    test('laatste 30 dagen tegenover de 30 daarvoor', () {
      final runs = [
        _run(now.subtract(const Duration(days: 2)), km: 10, sec: 3000, hr: 150),
        _run(now.subtract(const Duration(days: 9)), km: 10, sec: 3000, hr: 140),
        _run(now.subtract(const Duration(days: 40)), km: 10, sec: 3300),
      ];
      final k = logKpis(runs, now)!;
      expect(k.runs, 2);
      expect(k.km.value, 20);
      expect(k.km.previous, 10);
      expect(k.km.changePct, 100);
      expect(k.pace.value, 300);
      expect(k.pace.changePct! < 0, isTrue, reason: 'sneller = lager tempo');
      expect(k.heartRate.value, 145);
      expect(k.heartRate.previous, isNull);
      expect(k.km.weeks.length, 8);
      expect(k.km.weeks.last, 10);
    });

    test('te weinig runs: geen vakken', () {
      expect(logKpis([_run(now)], now), isNull);
    });
  });

  test('staafjes tonen score, temperatuur of regen', () {
    final s = StartTimeScore(
      start: DateTime(2026, 12, 2, 16),
      score: 97,
      weather: HourWeather(time: DateTime(2026, 12, 2, 16), temperature: 11, feelsLike: 9, windSpeed: 10, precipitationProbability: 40),
      reasons: const [],
    );
    expect(hourValue(s, HourMetric.score).$2, '97');
    expect(hourValue(s, HourMetric.temp).$2, '9°');
    expect(hourValue(s, HourMetric.rain).$2, '40%');
    for (final m in HourMetric.values) {
      final f = hourValue(s, m).$1;
      expect(f > 0 && f <= 1, isTrue);
    }
  });

  test('aftellen tot het beste moment', () {
    final now = DateTime(2026, 12, 2, 15, 40);
    expect(LiveCountdown.applies(DateTime(2026, 12, 2, 16, 35), now: now), isTrue);
    expect(LiveCountdown.applies(DateTime(2026, 12, 2, 15, 0), now: now), isFalse);
    expect(LiveCountdown.applies(DateTime(2026, 12, 3, 9), now: now), isFalse, reason: 'meer dan 6 uur weg');
  });

  test('waarden onder de vinger in de rungrafiek', () {
    final s = RunStreams(
      time: const [0, 100, 200, 300],
      distance: const [0, 300, 600, 900],
      heartRate: const [120, 140, 150, 160],
      altitude: const [2, 4, 6, 8],
    );
    final p = runPointAt(s, paceSeries(s), 610);
    expect(p.heartRate, 160, reason: 'eerste meetpunt op of na 610 m');
    expect(p.altitude, 8);
  });

  testWidgets('rungrafiek en zonering tekenen zonder fouten, ook bij tikken', (tester) async {
    final s = RunStreams(time: [for (var i = 0; i < 60; i++) i * 10.0], distance: [for (var i = 0; i < 60; i++) i * 33.0]);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(children: [
          RunChart(streams: s),
          const ZonesDonut(seconds: [60, 600, 120, 30, 0], colors: [Colors.grey, Colors.green, Colors.amber, Colors.orange, Colors.red], center: '74%', caption: 'rustig'),
        ]),
      ),
    ));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('74%'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byType(RunChart)));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
