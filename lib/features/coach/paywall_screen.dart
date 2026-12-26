import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n.dart';
import '../../core/supabase.dart';
import '../../core/theme.dart';
import '../../shared/film.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/billing_service.dart';
import '../../shared/widgets.dart';
import '../profile/privacy_screen.dart';
import 'premium_example.dart';

/// Premium-pagina: uitleg in donker-goud, daarna de paywall van RevenueCat
/// (maand, jaar of lifetime). Met Premium: het Customer Center om te beheren.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _busy = false;

  /// Wacht tot de server het abonnement heeft verwerkt (meestal een paar seconden).
  Future<bool> _waitForPremium() async {
    for (var i = 0; i < 15; i++) {
      ref.invalidate(profileProvider);
      final p = await ref.read(profileProvider.future);
      if (p?.isPremium ?? false) return true;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return false;
  }

  /// Voert een betaalactie uit met laadrondje en nette foutmelding.
  Future<void> _run(Future<void> Function(String userId) action) async {
    final user = ref.read(currentUserProvider);
    if (user == null || _busy) return;
    setState(() => _busy = true);
    try {
      await action(user.id);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPaywall() => _run((userId) async {
        final outcome = await ref.read(billingServiceProvider).presentPaywall(userId);
        if (outcome == PaywallOutcome.closed || !mounted) return;
        final active = await _waitForPremium();
        if (!mounted) return;
        showMessage(
          context,
          active
              ? tr('Welkom bij Kadans Premium! Je coach staat klaar.')
              : tr('Betaling ontvangen. Je Premium wordt zo geactiveerd.'),
        );
        if (active && context.canPop()) context.pop();
      });

  Future<void> _openCustomerCenter() => _run((userId) async {
        await ref.read(billingServiceProvider).presentCustomerCenter(
              userId,
              onRestored: () => ref.invalidate(profileProvider),
            );
        // Opgezegd of gewijzigd? De server weet het via de webhook; even verversen.
        ref.invalidate(profileProvider);
      });

  Future<void> _restore() => _run((userId) async {
        final found = await ref.read(billingServiceProvider).restore(userId);
        if (!mounted) return;
        if (!found) {
          showMessage(context, tr('Geen aankoop gevonden op dit Google-account.'));
          return;
        }
        await _waitForPremium();
        if (!mounted) return;
        showMessage(context, tr('Je aankoop is teruggezet.'));
      });

  @override
  Widget build(BuildContext context) {
    final billing = ref.watch(billingServiceProvider);
    final serverPremium = ref.watch(profileProvider).value?.isPremium ?? false;
    final storePremium = ref.watch(revenueCatPremiumProvider).value ?? false;
    final premium = serverPremium || storePremium;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          FilmHero(
            film: Film.baannacht,
            height: 420,
            size: 54,
            title: tr('Een coach die je kent.'),
            sub: tr('Vraag alles over je training, elke dag tot 30 keer.'),
            top: Row(children: [
              const BackButton(),
              Expanded(child: Text(tr('Kadans Premium'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              FilmRow(title: tr('Trainingsweken op maat'), sub: tr('Past zich aan als je een dag mist')),
              FilmRow(title: tr('Wedstrijdplan'), sub: tr('Tempo, kleding en drinken')),
              FilmRow(title: tr('Uitleg na elke run'), sub: tr('Wat ging goed, wat kan beter')),
              FilmRow(title: tr('Alle posterstijlen'), sub: tr('En een extra deelkaart')),
              const SizedBox(height: 24),
              const PremiumExample(),
              const SizedBox(height: 24),
              if (!billing.isAvailable)
                _Note(
                  billing.isTestStoreKey
                      ? tr('Deze versie gebruikt de testsleutel van RevenueCat. Die werkt alleen in een testversie van de app, '
                          'niet in deze APK. Abonnementen zijn hier daarom nog niet beschikbaar.')
                      : tr('Abonnementen zijn binnenkort beschikbaar. Zodra de app in de Play Store staat, '
                          'kun je hier je gratis proefmaand starten.'),
                )
              else if (premium) ...[
                _Note(tr('Je hebt Kadans Premium. Bedankt voor je steun.')),
                const SizedBox(height: 16),
                FilledButton(onPressed: _busy ? null : _openCustomerCenter, child: _label(tr('Abonnement beheren'))),
              ] else ...[
                FilledButton(onPressed: _busy ? null : _openPaywall, child: _label(tr('Kies je lidmaatschap'))),
                const SizedBox(height: 10),
                Text(
                  tr('Per maand, per jaar of één keer voor altijd. Abonnementen verlengen automatisch; '
                      'opzeggen kan altijd in Google Play.'),
                  style: TextStyle(color: RwColors.subtle, fontSize: 15, height: 1.45),
                ),
                const SizedBox(height: 22),
                for (final text in [
                  tr('Wat gratis is, blijft gratis. We zetten nooit iets achter de betaalmuur dat je nu gratis hebt.'),
                  tr('Gaat de prijs ooit omhoog, dan hoor je dat ruim van tevoren in de app.'),
                  tr('Je runs zijn van jou: alles exporteren kan altijd, ook zonder Premium.'),
                ])
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: _Note(text)),
              ],
              const SizedBox(height: 8),
              if (billing.isAvailable && !premium) TextButton(onPressed: _busy ? null : _restore, child: Text(tr('Aankoop terugzetten'))),
              TextButton(onPressed: () => openPrivacy(context), child: Text(tr('Privacyverklaring'))),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) =>
      _busy ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: RwColors.accentDark)) : Text(text);
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: TextStyle(color: RwColors.muted, fontSize: 17, height: 1.45));
}
