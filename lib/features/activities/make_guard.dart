import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter/rendering.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/error_reporter.dart';

/// Vangnet bij zwaar werk (afbeelding of video maken): zet een vlag aan zolang het bezig is.
/// Staat de vlag bij de volgende keer nog aan, dan is de app er midden in gestopt (meestal geheugen).
/// Dan maken we voortaan een lichtere versie en melden we dat, en komt er een melding in `app_errors`.
class MakeGuard {
  MakeGuard._();

  static const _open = 'make_guard_open';
  static const _light = 'make_guard_light';

  /// [light]: lichtere versie maken. [warn]: de vorige keer bleef er iets hangen (nu eenmalig melden).
  static Future<({bool light, bool warn})> start(String what) async {
    try {
      final p = await SharedPreferences.getInstance();
      final left = p.getString(_open);
      if (left != null) {
        await p.setBool(_light, true);
        ErrorReporter.report(StateError('App stopte tijdens maken ($left)'), null, context: 'make_guard');
      }
      await p.setString(_open, what);
      return (light: p.getBool(_light) ?? false, warn: left != null);
    } catch (_) {
      return (light: false, warn: false);
    }
  }

  static Future<void> done() async {
    try {
      await (await SharedPreferences.getInstance()).remove(_open);
    } catch (e, st) {
      ErrorReporter.quiet(e, st, 'make_guard.dart');
    }
  }
}

/// Maakt een png van een kaart (1080 px breed, na een eerdere crash 720). Geeft null als het niet lukt.
Future<Uint8List?> boundaryPng(RenderRepaintBoundary b, {VoidCallback? onLighter}) async {
  final m = await MakeGuard.start('afbeelding');
  if (m.warn) onLighter?.call();
  ui.Image? image;
  try {
    image = await b.toImage(pixelRatio: (m.light ? 720 : 1080) / b.size.width);
    final d = await image.toByteData(format: ui.ImageByteFormat.png);
    return d?.buffer.asUint8List();
  } finally {
    image?.dispose();
    await MakeGuard.done();
  }
}
