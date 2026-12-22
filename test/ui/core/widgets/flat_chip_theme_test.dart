import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/flat_chip_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('chips use the app font, with and without the flat theme', (
    tester,
  ) async {
    Widget chip(String label, {bool selected = false}) =>
        FilterChip(label: Text(label), selected: selected, onSelected: (_) {});
    await tester.pumpWidget(
      wrapScrollableCard(
        Column(
          children: [
            chip('plain'),
            FlatChipTheme(
              child: Column(
                children: [chip('flat'), chip('picked', selected: true)],
              ),
            ),
          ],
        ),
      ),
    );
    for (final label in ['plain', 'flat', 'picked']) {
      final text = tester.widget<RichText>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      expect(text.text.style?.fontFamily, AppTheme.fontFamily, reason: label);
    }
  });
}
