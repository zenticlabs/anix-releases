import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('two options flip on tap without a sheet', (tester) async {
    bool? reported;
    await tester.pumpWidget(
      wrapCardForTest(
        child: ChoiceField<bool>(
          label: 'Order',
          value: false,
          options: const [
            (value: false, label: 'Descending'),
            (value: true, label: 'Ascending'),
          ],
          onChanged: (v) => reported = v,
        ),
      ),
    );
    await tester.tap(find.text('Descending'));
    await tester.pumpAndSettle();
    expect(reported, isTrue);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a long list opens rows with a search; a tap picks and closes', (
    tester,
  ) async {
    int? reported;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: ChoiceField<int>(
          label: 'Year',
          value: 2024,
          options: [for (var y = 1917; y <= 2027; y++) (value: y, label: '$y')],
          onChanged: (v) => reported = v,
        ),
      ),
    );
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Opens near the current choice.
    expect(find.text('2024'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), '198');
    await tester.pump();
    expect(find.text('2024'), findsOneWidget);
    await tester.tap(find.text('1985'));
    await tester.pumpAndSettle();
    expect(reported, 1985);
    expect(find.byType(TextField), findsNothing);
  });
}
