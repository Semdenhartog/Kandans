import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:runwise/data/services/weather_service.dart';

void main() {
  test('0,1 mm met 0% kans heet geen motregen (naast "Zeker droog")', () {
    expect(calmWeatherCode(51, 0.1, 0), 3);
    expect(weatherLabel(calmWeatherCode(51, 0.1, 0)), 'Bewolkt');
  });

  test('echte regen, twijfel en gevaarlijk weer blijven staan', () {
    expect(calmWeatherCode(51, 0.3, 0), 51, reason: 'genoeg millimeters');
    expect(calmWeatherCode(61, 0.1, 40), 61, reason: 'reële kans');
    expect(calmWeatherCode(56, 0.1, 0), 56, reason: 'ijzel');
    expect(calmWeatherCode(95, 0.0, 0), 95, reason: 'onweer');
    expect(calmWeatherCode(51, null, null), 51, reason: 'geen gegevens');
  });

  // Supabase in Dart sorteert zonder `ascending:` aflopend (anders dan SQL en supabase-js). Daardoor was "volgende
  // training" de laatste van het schema en stonden routepunten achterstevoren.
  test('elke .order() noemt de richting', () {
    final re = RegExp(r"\.order\('[^']+'\)");
    final bad = <String>[
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart'))
          for (final m in re.allMatches(f.readAsStringSync())) '${f.path}: ${m.group(0)}',
    ];
    expect(bad, isEmpty, reason: 'Zet ascending: true of false erbij:\n${bad.join('\n')}');
  });
}
