import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('InlineUndoPill undoes at a tap and fits at 1.6x', (
    tester,
  ) async {
    var undos = 0;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: InlineUndoPill(onTap: () => undos++),
      ),
    );
    await tester.tap(find.text('Undo'));
    expect(undos, 1);
    expect(tester.takeException(), isNull);
  });
}
