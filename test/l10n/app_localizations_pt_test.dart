import 'dart:convert';
import 'dart:io';

import 'package:anix/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Portuguese counts 0 as singular ("one"), so every plural needs its own
  // "=0" case or 0 titles would read "1 título".
  test('zero reads as plural in Portuguese', () {
    final l10n = lookupAppLocalizations(const Locale('pt'));
    expect(l10n.showTitlesCount(0), 'Mostrar 0 títulos');
    expect(l10n.showTitlesCount(1), 'Mostrar 1 título');
    expect(l10n.titlesCount(0), '0 títulos');
    expect(l10n.episodesToWatch(0), '0 episódios para ver');
  });

  test('every Portuguese plural has a zero case', () {
    final arb =
        jsonDecode(File('lib/l10n/app_pt.arb').readAsStringSync())
            as Map<String, dynamic>;
    final missing = [
      for (final MapEntry(:key, :value) in arb.entries)
        if (value is String &&
            value.contains(', plural,') &&
            !value.contains('=0{'))
          key,
    ];
    expect(missing, isEmpty);
  });
}
