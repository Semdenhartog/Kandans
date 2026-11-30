import 'dart:math' as math;

/// Vaste sleutel van een opgenomen run (wordt `external_id`). Dezelfde sleutel bij opnieuw versturen
/// of na een herstelde opname, dus de server maakt er nooit twee runs van.
String newRunSaveId() {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final r = math.Random.secure();
  return 'rw${DateTime.now().millisecondsSinceEpoch}${List.generate(10, (_) => chars[r.nextInt(chars.length)]).join()}';
}
