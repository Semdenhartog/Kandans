import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../shared/film.dart';
import '../../core/appearance.dart';
import '../../core/i18n.dart';
import '../../shared/language_picker.dart';

/// Gemeenschappelijke opmaak voor login, registratie en activatie.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FilmHero(
                film: Film.mist,
                height: 330,
                size: 48,
                title: tr(title),
                sub: tr(subtitle),
                top: const Align(alignment: Alignment.centerLeft, child: RunWiseLogo(height: 30)),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 24 + MediaQuery.paddingOf(context).bottom),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                  ),
                ),
              ),
            ]),
          ),
        ),
        // Taal kiezen, meteen op het beginscherm. Bovenop de scrollende inhoud, anders vangt die de tik af.
        const SafeArea(child: Align(alignment: Alignment.topRight, child: Padding(padding: EdgeInsets.all(8), child: LanguageButton()))),
      ]),
    );
  }
}

class RunWiseLogo extends StatelessWidget {
  const RunWiseLogo({super.key, this.height = 30});

  /// Hoogte van het merkteken; het woordmerk schaalt mee.
  final double height;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: tr('Kadans'),
      image: true,
      child: kadansLockup(height: height * 1.15),
    );
  }
}

class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Text(message!, style: TextStyle(color: RwColors.danger)),
    );
  }
}

class BusyButton extends StatelessWidget {
  const BusyButton({super.key, required this.label, required this.busy, required this.onPressed});

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: RwColors.accentDark),
            )
          : Text(label),
    );
  }
}
