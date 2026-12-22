import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every language must translate every key of the English template, with the
/// same placeholders, so no screen falls back to another language.
void main() {
  Map<String, dynamic> load(String locale) =>
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;
  // Not the words of a plural's branches: `=1{title} other{titles}`.
  Set<String> placeholders(String message) => RegExp(
    r'(?<!=\d|other)\{(\w+)[,}]',
  ).allMatches(message).map((m) => m[1]!).toSet();

  final template = load('en');
  final messages = {
    for (final e in template.entries)
      if (!e.key.startsWith('@')) e.key: e.value as String,
  };
  final locales = Directory('lib/l10n')
      .listSync()
      .map((f) => RegExp(r'app_(\w+)\.arb$').firstMatch(f.path)?[1])
      .whereType<String>()
      .where((l) => l != 'en')
      .toList();

  test('there are translations besides the template', () {
    expect(locales, containsAll(['pt', 'es']));
  });

  for (final locale in locales) {
    test('app_$locale.arb matches the template keys and placeholders', () {
      final arb = load(locale);
      final keys = arb.keys.where((k) => !k.startsWith('@')).toSet();
      expect(
        keys.difference(messages.keys.toSet()),
        isEmpty,
        reason: 'keys missing from app_en.arb',
      );
      expect(
        messages.keys.toSet().difference(keys),
        isEmpty,
        reason: 'keys not translated in app_$locale.arb',
      );
      for (final key in messages.keys) {
        expect(
          placeholders(arb[key] as String),
          placeholders(messages[key]!),
          reason: '$key placeholders differ in app_$locale.arb',
        );
      }
    });
  }

  test('every template placeholder is declared with a type', () {
    for (final key in messages.keys) {
      final names = placeholders(messages[key]!);
      if (names.isEmpty) continue;
      final meta = template['@$key'];
      expect(meta, isA<Map<String, dynamic>>(), reason: '@$key missing');
      final declared = (meta as Map<String, dynamic>)['placeholders'] as Map;
      expect(declared.keys.toSet(), names, reason: '@$key placeholders');
      for (final p in declared.values) {
        expect(
          (p as Map)['type'],
          isNot('Object'),
          reason: '@$key: give placeholders a concrete type',
        );
      }
    }
  });
}
