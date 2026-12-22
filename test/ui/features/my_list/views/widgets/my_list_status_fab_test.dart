import 'package:anix/ui/features/my_list/views/widgets/my_list_status_fab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets('opens the statuses at 1.6x text', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: Center(
          child: MyListStatusFab(label: 'Planning', onTap: () => taps++),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Planning'));
    expect(taps, 1);
  });
}
