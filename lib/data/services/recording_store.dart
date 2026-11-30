import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/error_reporter.dart';
import '../../domain/run_recorder.dart';

/// Bewaart een lopende opname op de telefoon, zodat je run niet verloren gaat als
/// Android de app afsluit of je telefoon uitvalt.
class RecordingStore {
  RecordingStore._();

  /// Alleen voor tests: map in plaats van de documentenmap van de app.
  @visibleForTesting
  static Directory? testDir;

  static Future<File> _file() async =>
      File('${(testDir ?? await getApplicationDocumentsDirectory()).path}/active_run.json');

  // Alles achter elkaar: twee opslagen tegelijk delen anders het .tmp-bestand, en een opslag die
  // nog wachtte mag een gewiste tussenstand niet terugzetten (dan kwam de run dubbel terug).
  static Future<void> _queue = Future.value();
  static int _generation = 0;

  static Future<void> _then(Future<void> Function() job) =>
      _queue = _queue.catchError((Object _) {}).then((_) => job()); // Eén fout houdt de rij niet op.

  static Future<void> save(RunRecording r) {
    final gen = _generation;
    final snapshot = r.toSnapshot(); // Nu vastleggen, niet pas als het aan de beurt is.
    return _then(() async {
      if (gen == _generation) await _write(snapshot);
    });
  }

  static Future<void> _write(Map<String, dynamic> snapshot) async {
    try {
      final f = await _file();
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(jsonEncode(snapshot), flush: true);
      await tmp.rename(f.path);
    } catch (e, st) {
      // Mislukt het bewaren, dan kan een run na een crash verloren gaan: wel willen weten.
      ErrorReporter.report(e, st, context: 'RecordingStore.save').ignore();
    }
  }

  /// Een onderbroken run (of null). Runs ouder dan 2 dagen tellen niet meer.
  static Future<RunRecording?> load() async {
    try {
      final f = await _file();
      if (!await f.exists()) return null;
      if (DateTime.now().difference(await f.lastModified()) > const Duration(days: 2)) {
        await f.delete();
        return null;
      }
      final r = RunRecording.fromSnapshot(jsonDecode(await f.readAsString()));
      if (r == null || (r.distance < 100 && r.movingSeconds < 60)) {
        await f.delete();
        return null;
      }
      return r;
    } catch (e, st) {
      ErrorReporter.report(e, st, context: 'RecordingStore.load').ignore();
      return null;
    }
  }

  /// Pas aanroepen als de run veilig staat (online opgeslagen of in de wachtrij), of bewust is weggegooid.
  static Future<void> clear() {
    _generation++;
    return _then(() async {
      try {
        final f = await _file();
        if (await f.exists()) await f.delete();
      } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'recording_store.dart'); }
    });
  }
}
