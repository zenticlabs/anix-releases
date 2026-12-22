import 'package:anix/ui/core/widgets/tab_cross_fade.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final taps = <int>[];
  setUp(taps.clear);

  Widget page(int index, {bool still = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: TabCrossFade(
        index: index,
        children: [
          for (var i = 0; i < 3; i++)
            GestureDetector(
              onTap: () => taps.add(i),
              child: ColoredBox(color: Colors.black, child: Text('page $i')),
            ),
        ],
      ),
    ),
  );

  /// How opaque each page is drawn; null when it isn't.
  List<double?> shown(WidgetTester tester) => [
    for (var i = 0; i < 3; i++)
      Visibility.of(tester.element(find.text('page $i')))
          ? tester
                .widget<FadeTransition>(
                  find
                      .ancestor(
                        of: find.text('page $i'),
                        matching: find.byType(FadeTransition),
                      )
                      .first,
                )
                .opacity
                .value
          : null,
  ];

  testWidgets('always keeps a fully drawn page, both ways', (tester) async {
    await tester.pumpWidget(page(0));
    expect(shown(tester), [1, null, null]);

    await tester.pumpWidget(page(2));
    expect(shown(tester), [1, null, 0]);
    await tester.pump(const Duration(milliseconds: 75));
    expect(shown(tester)[0], 1);
    expect(shown(tester)[2], inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(shown(tester), [null, null, 1]);

    await tester.pumpWidget(page(0));
    await tester.pump(const Duration(milliseconds: 75));
    expect(shown(tester)[0], 1);
    expect(shown(tester)[2], inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(shown(tester), [1, null, null]);
  });

  testWidgets('a quick second change goes straight to the last page', (
    tester,
  ) async {
    await tester.pumpWidget(page(0));
    await tester.pumpWidget(page(1));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(page(2));
    await tester.pumpAndSettle();
    expect(shown(tester), [null, null, 1]);
  });

  testWidgets('touches reach the new page at once', (tester) async {
    await tester.pumpWidget(page(2));
    await tester.pumpWidget(page(0));
    await tester.tapAt(const Offset(5, 5));
    expect(taps, [0]);
    await tester.pumpAndSettle();
  });

  testWidgets('just switches with reduced motion', (tester) async {
    await tester.pumpWidget(page(0, still: true));
    await tester.pumpWidget(page(1, still: true));
    expect(shown(tester), [null, 1, null]);
  });
}
