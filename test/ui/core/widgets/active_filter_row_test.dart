import 'package:anix/ui/core/widgets/active_filter_pill.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('many filters stay on one line up to the screen edges', (
    tester,
  ) async {
    final removed = <int>[];
    var cleared = false;
    await tester.pumpWidget(
      wrapCardForTest(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ActiveFilterRow(
            pageInset: 16,
            onClear: () => cleared = true,
            filters: [
              for (var i = 0; i < 9; i++)
                (
                  label: 'without Tag $i',
                  color: Colors.orange,
                  onRemove: () => removed.add(i),
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ActiveFilterRow)).height, 32);
    final row = tester.getRect(find.byType(ListView));
    final page = tester.getRect(find.byType(Padding).first);
    expect(row.left, page.left);
    expect(row.right, page.right);

    await tester.tap(find.byType(ActiveFilterPill).first);
    expect(removed, [0]);
    await tester.scrollUntilVisible(find.text('Clear all'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear all'));
    expect(cleared, isTrue);
    expect(tester.takeException(), isNull);
  });
}
