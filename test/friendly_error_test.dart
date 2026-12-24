import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:runwise/core/i18n.dart';
import 'package:runwise/core/supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => LanguageController.instance.set(AppLanguage.nl));

  test('bekende inlogfouten krijgen een Nederlandse zin', () {
    expect(friendlyError(const AuthException('Invalid login credentials')), contains('klopt niet'));
    expect(friendlyError(const AuthException('Email not confirmed')), contains('bevestigd'));
    expect(friendlyError(const AuthException('User already registered')), contains('bestaat al'));
    expect(friendlyError(const AuthException('Token has expired or is invalid')), contains('verlopen'));
    expect(friendlyError(const AuthException('email rate limit exceeded')), contains('Te veel pogingen'));
  });

  test('databasefout toont de code, niet de ruwe tekst', () {
    final t = friendlyError(const PostgrestException(message: 'secret detail', code: '42501'));
    expect(t, contains('42501'));
    expect(t, isNot(contains('secret detail')));
  });

  test('geen verbinding wordt herkend', () {
    expect(friendlyError(Exception('SocketException: failed host lookup')), contains('internetverbinding'));
  });

  test('overige fouten: tekst zonder "Exception: "', () {
    expect(friendlyError(Exception('Iets anders')), 'Iets anders');
  });

  test('time-out krijgt een eigen melding', () {
    expect(friendlyError(TimeoutException('x')), contains('duurt te lang'));
  });

  test('foutmeldingen zijn in elke taal vertaald', () async {
    final fouten = <Object>[
      const AuthException('Invalid login credentials'),
      const AuthException('Email not confirmed'),
      const AuthException('User already registered'),
      const AuthException('Token has expired or is invalid'),
      const AuthException('Password should be longer'),
      const AuthException('email rate limit exceeded'),
      const PostgrestException(message: 'x'),
      TimeoutException('x'),
      Exception('SocketException: x'),
    ];
    final nl = fouten.map(friendlyError).toList();
    for (final taal in AppLanguage.values.where((l) => l != AppLanguage.nl)) {
      await LanguageController.instance.set(taal);
      for (var i = 0; i < fouten.length; i++) {
        final t = friendlyError(fouten[i]);
        expect(t, isNot(nl[i]), reason: '${taal.code}: ${nl[i]}');
        expect(t, isNot(contains('onbekend')));
        expect(t, isNot(contains('{')));
      }
    }
    await LanguageController.instance.set(AppLanguage.en);
    expect(friendlyError(const AuthException('Invalid login credentials')), 'Email address or password is incorrect.');
  });
}
