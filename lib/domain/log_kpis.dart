import '../data/models/models.dart';

/// Eén cijfervak in het Logboek: waarde over de laatste 30 dagen, verschil met de 30 dagen daarvoor,
/// en een reeks van 8 weken voor het minigrafiekje.
class LogKpi {
  const LogKpi({required this.value, required this.previous, required this.weeks});
  final double? value, previous;
  final List<double?> weeks;

  /// Verschil in procent (null als er geen vorige waarde is).
  double? get changePct => value == null || previous == null || previous == 0 ? null : (value! - previous!) / previous! * 100;
}

class LogKpis {
  const LogKpis({required this.km, required this.seconds, required this.pace, required this.heartRate, required this.runs});
  final LogKpi km, seconds, pace, heartRate;
  final int runs;
}

/// Cijfers voor het Logboek, of null als er in de laatste 60 dagen minder dan 3 runs zijn
/// (dan zeggen vergelijkingen en grafiekjes nog niets).
LogKpis? logKpis(List<Activity> all, DateTime now) {
  final end = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
  final mid = end.subtract(const Duration(days: 30)), start = end.subtract(const Duration(days: 60));
  bool inRange(Activity a, DateTime from, DateTime to) {
    final t = a.startedAt.toLocal();
    return !t.isBefore(from) && t.isBefore(to);
  }

  final cur = [for (final a in all) if (inRange(a, mid, end)) a];
  final prev = [for (final a in all) if (inRange(a, start, mid)) a];
  if (cur.length + prev.length < 3) return null;

  double? sum(List<Activity> xs, double Function(Activity) f) => xs.isEmpty ? null : xs.fold<double>(0, (t, a) => t + f(a));
  double? paceOf(List<Activity> xs) {
    final m = xs.fold<double>(0, (t, a) => t + a.distanceMeters), s = xs.fold<double>(0, (t, a) => t + a.movingTimeSeconds);
    return m < 500 ? null : s / (m / 1000);
  }

  double? hrOf(List<Activity> xs) {
    final withHr = [for (final a in xs) if (a.averageHeartRate != null) a];
    if (withHr.isEmpty) return null;
    // Gewogen naar tijd: een lange rustige run telt zwaarder dan een kort rondje.
    final t = withHr.fold<double>(0, (s, a) => s + a.movingTimeSeconds);
    return t <= 0 ? null : withHr.fold<double>(0, (s, a) => s + a.averageHeartRate! * a.movingTimeSeconds) / t;
  }

  final weeks = <List<Activity>>[
    for (var w = 7; w >= 0; w--) [for (final a in all) if (inRange(a, end.subtract(Duration(days: 7 * (w + 1))), end.subtract(Duration(days: 7 * w)))) a],
  ];
  LogKpi kpi(double? Function(List<Activity>) f, {bool zeroWeeks = false}) => LogKpi(
        value: f(cur),
        previous: f(prev),
        weeks: [for (final w in weeks) f(w) ?? (zeroWeeks ? 0 : null)],
      );
  return LogKpis(
    km: kpi((xs) => sum(xs, (a) => a.distanceMeters / 1000), zeroWeeks: true),
    seconds: kpi((xs) => sum(xs, (a) => a.movingTimeSeconds.toDouble()), zeroWeeks: true),
    pace: kpi(paceOf),
    heartRate: kpi(hrOf),
    runs: cur.length,
  );
}
