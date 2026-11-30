import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:runwise/data/services/recording_store.dart';
import 'package:runwise/domain/geo.dart';
import 'package:runwise/domain/run_recorder.dart';

/// Een run van ruim 1 km in 6 minuten, zodat [RecordingStore.load] hem niet als "te kort" weggooit.
RunRecording _run() {
  final r = RunRecording();
  r.startedAt = DateTime.now().subtract(const Duration(minutes: 7));
  r.distance = 1200;
  r.movingSeconds = 360;
  r.track.addAll(const [LatLng(52.15, 5.59), LatLng(52.16, 5.60)]);
  return r;
}

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('recording_store_test');
    RecordingStore.testDir = dir;
  });

  tearDown(() async {
    RecordingStore.testDir = null;
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('de vaste sleutel gaat mee in de tussenstand (herstelde run wordt nooit dubbel)', () async {
    final r = _run();
    await RecordingStore.save(r);
    final back = await RecordingStore.load();
    expect(back, isNotNull);
    expect(back!.saveId, r.saveId);
    expect(back.distance, 1200);
  });

  test('elke run heeft een eigen sleutel', () {
    expect(_run().saveId, isNot(_run().saveId));
    expect(_run().saveId, startsWith('rw'));
  });

  test('stoppen bewaart de eindstand; pas na wissen is hij weg', () async {
    await RecordingStore.save(_run());
    expect(await RecordingStore.load(), isNotNull);
    await RecordingStore.clear();
    expect(await RecordingStore.load(), isNull);
  });

  test('een opslag die nog wachtte zet een gewiste tussenstand niet terug', () async {
    final r = _run();
    // Zonder await: precies wat de recorder doet (elke 15 s, op de achtergrond).
    final late1 = RecordingStore.save(r);
    final late2 = RecordingStore.save(r);
    await RecordingStore.clear();
    await Future.wait([late1, late2]);
    expect(await RecordingStore.load(), isNull);
    expect(File('${dir.path}/active_run.json.tmp').existsSync(), isFalse);
  });

  test('na wissen werkt opslaan weer gewoon (volgende run)', () async {
    await RecordingStore.clear();
    await RecordingStore.save(_run());
    expect(await RecordingStore.load(), isNotNull);
  });
}
