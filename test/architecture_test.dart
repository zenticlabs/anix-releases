// Guards the layers of the app (`ui → data → domain`): each rule
// lists what a group of files must not import.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

typedef _Rule = ({
  String name,
  bool Function(String path) appliesTo,
  List<String> forbidden,

  /// Files allowed to break it, and why.
  Map<String, String> exceptions,
});

bool _isViewModel(String path) => path.contains('/view_models/');

final List<_Rule> _rules = [
  (
    name: 'domain is pure Dart and knows no other layer',
    appliesTo: (path) => path.startsWith('lib/domain/'),
    forbidden: [
      'package:flutter/',
      'package:anix/data/',
      'package:anix/ui/',
      'package:anix/routing/',
      'package:anix/l10n/',
    ],
    exceptions: {},
  ),
  (
    name: 'data knows no screen and no text',
    appliesTo: (path) => path.startsWith('lib/data/'),
    forbidden: [
      'package:flutter/material.dart',
      'package:flutter/widgets.dart',
      'package:anix/ui/',
      'package:anix/routing/',
      'package:anix/l10n/',
    ],
    exceptions: {},
  ),
  (
    name: 'services know no repository',
    appliesTo: (path) => path.startsWith('lib/data/services/'),
    forbidden: ['package:anix/data/repositories/'],
    exceptions: {},
  ),
  (
    name:
        'ViewModels reach services only through repositories, and hold no '
        'widget or text',
    appliesTo: _isViewModel,
    forbidden: [
      'package:flutter/material.dart',
      'package:flutter/widgets.dart',
      'package:anix/data/services/',
      'package:anix/routing/',
      'package:anix/l10n/',
    ],
    exceptions: {},
  ),
  (
    name: 'views and shared UI go through ViewModels',
    appliesTo: (path) => path.startsWith('lib/ui/') && !_isViewModel(path),
    forbidden: ['package:anix/data/'],
    exceptions: {
      'lib/ui/core/utils/share_card_view_model.dart':
          'a ViewModel two features share',
      'lib/ui/core/l10n/phone_notification_texts.dart':
          'gives the repository its texts',
    },
  ),
  (
    name: 'shared UI knows no feature',
    appliesTo: (path) => path.startsWith('lib/ui/core/'),
    forbidden: ['package:anix/ui/features/', 'package:anix/routing/'],
    exceptions: {},
  ),
];

final _directive = RegExp(
  r'''^(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

void main() {
  final imports = {
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')))
      file.path.replaceAll(r'\', '/'): [
        for (final match in _directive.allMatches(file.readAsStringSync()))
          match.group(1)!,
      ],
  };

  for (final rule in _rules) {
    test(rule.name, () {
      final paths = imports.keys.where(rule.appliesTo);
      expect(paths, isNotEmpty);
      List<String> brokenBy(String path) => [
        for (final import in imports[path] ?? const <String>[])
          if (rule.forbidden.any(import.startsWith)) '$path → $import',
      ];
      expect(
        [
          for (final path in paths)
            if (!rule.exceptions.containsKey(path)) ...brokenBy(path),
        ],
        isEmpty,
        reason: 'The layers go ui → data → domain',
      );
      expect(
        rule.exceptions.keys.where((p) => brokenBy(p).isEmpty),
        isEmpty,
        reason: 'No longer needed: remove the exception',
      );
    });
  }
}
