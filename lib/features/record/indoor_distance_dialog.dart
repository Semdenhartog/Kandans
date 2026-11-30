import 'package:flutter/material.dart';

import '../../core/i18n.dart';

/// Loopband: afstand van het display van de loopband invullen.
Future<double?> askIndoorDistance(BuildContext context, {double estimate = 0}) async {
  final c = TextEditingController(text: estimate >= 100 ? (estimate / 1000).toStringAsFixed(2).replaceAll('.', ',') : '');
  final km = await showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr('Hoe ver liep je?')),
      content: TextField(
        controller: c,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: tr('Afstand in km (van de loopband)'),
          hintText: tr('bijv. 5,2'),
          helperText: estimate >= 100 ? 'Geschat uit je snelheid. Klopt het display anders? Pas het aan.' : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('Terug'))),
        FilledButton(
          onPressed: () {
            final v = double.tryParse(c.text.trim().replaceAll(',', '.'));
            if (v != null && v > 0 && v < 100) Navigator.pop(ctx, v);
          },
          child: Text(tr('Opslaan')),
        ),
      ],
    ),
  );
  c.dispose();
  return km == null ? null : km * 1000;
}
