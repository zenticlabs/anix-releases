import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('chips use the app font', (tester) async {
    await tester.pumpWidget(
      wrapScrollableCard(
        Column(
          children: [
            InputChip(label: const Text('filter'), onDeleted: () {}),
            ActionChip(label: const Text('clear'), onPressed: () {}),
          ],
        ),
      ),
    );
    for (final label in ['filter', 'clear']) {
      final text = tester.widget<RichText>(
        find.descendant(of: find.text(label), matching: find.byType(RichText)),
      );
      expect(text.text.style?.fontFamily, AppTheme.fontFamily, reason: label);
    }
  });
}
