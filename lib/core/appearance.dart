import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'package:runwise/core/error_reporter.dart';

/// Kleine voorkeuren voor hoe de app opent. De stijl zelf is overal gelijk (Filmrol).
class AppearanceController extends ChangeNotifier {
  AppearanceController._();
  static final instance = AppearanceController._();

  /// Met welk tabblad de app opent: /today, /runs of /routes.
  static const startTabs = {'/today': 'Vandaag', '/runs': 'Logboek', '/routes': 'Routes'};
  String _startTab = '/today';
  String get startTab => _startTab;

  Future<void> setStartTab(String tab) async {
    if (!startTabs.containsKey(tab)) return;
    _startTab = tab;
    notifyListeners();
    try {
      await (await SharedPreferences.getInstance()).setString('start_tab', tab);
    } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'appearance.dart'); }
  }

  Future<void> load() async {
    try {
      final tab = (await SharedPreferences.getInstance()).getString('start_tab');
      if (tab != null && startTabs.containsKey(tab)) _startTab = tab;
    } catch (qE, qSt) { ErrorReporter.quiet(qE, qSt, 'appearance.dart'); }
  }
}

/// Bouwt alle schermen opnieuw op (na het wisselen van licht/donker), zonder dat je je plek kwijtraakt.
void rebuildAllChildren(BuildContext context) {
  void rebuild(Element el) {
    el.markNeedsBuild();
    el.visitChildren(rebuild);
  }

  (context as Element).visitChildren(rebuild);
}

/// Het Kadans-logo in de kleur van de huidige weergave.
/// Het Kadans-logo als één woord: de K van het logo met "ADANS" erachter, op de voet van de K (geen dubbele K).
/// [height] is de hoogte van de K. Standaard de gouden K; met [mark] een eigen K (bijv. ingekleurd).
Widget kadansLockup({required double height, Widget? mark, Color? color}) {
  final textHeight = height * 0.42;
  return Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      mark ?? Image.asset('assets/logo/k_goud.webp', height: height, excludeFromSemantics: true),
      SizedBox(width: textHeight * 0.56),
      kadansImage('assets/logo/adans.png', height: textHeight, color: color),
    ],
  );
}

Widget kadansImage(String asset, {double? width, double? height, Color? color, String? semanticLabel}) => Image.asset(
      asset,
      width: width,
      height: height,
      color: color ?? RwColors.text,
      colorBlendMode: BlendMode.srcIn,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
