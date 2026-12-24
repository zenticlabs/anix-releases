import 'package:anix/ui/core/tabs/picture_blend.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page(int? id) => MaterialApp(
    home: PictureBlend(
      id: id,
      image: null,
      child: id == null ? null : Text('picture $id'),
    ),
  );

  double opacityOf(WidgetTester tester, int id) => tester
      .widget<FadeTransition>(
        find.ancestor(
          of: find.text('picture $id'),
          matching: find.descendant(
            of: find.byType(PictureBlend),
            matching: find.byType(FadeTransition),
          ),
        ),
      )
      .opacity
      .value;

  testWidgets('the old picture stays whole under the new one', (tester) async {
    await tester.pumpWidget(page(1));
    expect(opacityOf(tester, 1), 1);

    await tester.pumpWidget(page(2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacityOf(tester, 1), 1);
    expect(opacityOf(tester, 2), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(find.text('picture 1'), findsNothing);
    expect(opacityOf(tester, 2), 1);

    // A section without a picture keeps the last one.
    await tester.pumpWidget(page(null));
    await tester.pumpAndSettle();
    expect(find.text('picture 2'), findsOneWidget);
  });
}
