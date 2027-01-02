import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  testWidgets('marks one more, says so for a moment and fits at 1.6x', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: Center(
          child: EntryStepButton(
            entry: sampleEntry(id: 1, progress: 1166, episodes: 1180),
            onTap: () => taps++,
          ),
        ),
      ),
    );
    final button = find.byType(EntryStepButton);
    expect(tester.getSize(button).width, greaterThanOrEqualTo(44));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(find.byIcon(AppIcons.check), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.check), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
