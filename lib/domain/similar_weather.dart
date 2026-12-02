import '../data/models/models.dart';

/// Een eerdere run bij vergelijkbaar weer, voor de tabel "Zo liep je bij dit weer" op Vandaag.
class SimilarRun {
  const SimilarRun(this.activity, this.paceSecPerKm);
  final Activity activity;
  final double paceSecPerKm;
}

/// Hoe je eerder liep bij ongeveer dit weer: gevoelstemperatuur binnen [degrees] graden
/// en (als beide bekend zijn) wind binnen [windKmh] km/u. Nieuwste eerst, hooguit [max].
/// Alleen runs van minstens 3 km, zodat een kort rondje de vergelijking niet scheef trekt.
List<SimilarRun> similarWeatherRuns(
  List<Activity> all,
  HourWeather w, {
  double degrees = 3,
  double windKmh = 10,
  int max = 4,
}) {
  final target = w.feelsLike ?? w.temperature;
  final out = <SimilarRun>[];
  final sorted = [...all]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  for (final a in sorted) {
    if (a.distanceMeters < 3000 || a.movingTimeSeconds <= 0) continue;
    final t = a.feelsLikeCelsius ?? a.temperatureCelsius;
    if (t == null || (t - target).abs() > degrees) continue;
    final wind = a.windSpeedKmh;
    if (wind != null && (wind - w.windSpeed).abs() > windKmh) continue;
    out.add(SimilarRun(a, a.movingTimeSeconds / (a.distanceMeters / 1000)));
    if (out.length >= max) break;
  }
  return out;
}

/// Gemiddeld tempo van die runs (s/km), of null bij minder dan 2 runs: één run zegt te weinig.
double? expectedPace(List<SimilarRun> runs) {
  if (runs.length < 2) return null;
  return runs.fold<double>(0, (a, r) => a + r.paceSecPerKm) / runs.length;
}
