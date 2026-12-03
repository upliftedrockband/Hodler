import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the translation files against regressions that the generator only
/// reports as warnings: missing keys silently fall back to English, and
/// untranslated values copied from the template ship English to users.
void main() {
  const locales = ['de', 'es', 'ar', 'fa'];

  Map<String, dynamic> readArb(String locale) {
    final file = File('lib/l10n/app_$locale.arb');
    expect(file.existsSync(), isTrue, reason: '${file.path} is missing');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  Iterable<String> messageKeys(Map<String, dynamic> arb) =>
      arb.keys.where((key) => !key.startsWith('@'));

  test('every locale defines every message key', () {
    final templateKeys = messageKeys(readArb('en')).toSet();

    for (final locale in locales) {
      final keys = messageKeys(readArb(locale)).toSet();
      expect(
        templateKeys.difference(keys),
        isEmpty,
        reason: '$locale is missing keys (they would fall back to English)',
      );
    }
  });

  test('authentication error keys are translated', () {
    final english = readArb('en');
    final authKeys =
        messageKeys(english).where((key) => key.startsWith('auth')).toSet();

    for (final locale in locales) {
      final arb = readArb(locale);
      final untranslated = authKeys.where((key) => arb[key] == english[key]);
      expect(
        untranslated,
        isEmpty,
        reason: '$locale still contains English auth messages',
      );
    }
  });
}
