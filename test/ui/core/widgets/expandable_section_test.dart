import 'package:anix/ui/core/widgets/expandable_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('starts collapsed with a badge and reveals the child on tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapCardForTest(
        child: const ExpandableSection(
          title: 'More options',
          activeCount: 2,
          child: Text('hidden field'),
        ),
      ),
    );
    expect(find.text('hidden field'), findsNothing);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('More options'));
    await tester.pumpAndSettle();
    expect(find.text('hidden field'), findsOneWidget);
    expect(find.text('2'), findsNothing);
  });
}
