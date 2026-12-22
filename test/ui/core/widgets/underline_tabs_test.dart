import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page({
    required int selected,
    required ValueChanged<int> onSelect,
    int count = 3,
  }) => MaterialApp(
    home: Scaffold(
      body: UnderlineTabs(
        tabs: [for (var i = 0; i < count; i++) UnderlineTab('Tab $i')],
        selectedIndex: selected,
        onSelect: onSelect,
      ),
    ),
  );

  TabController controller(WidgetTester tester) =>
      tester.widget<TabBar>(find.byType(TabBar)).controller!;

  testWidgets('reports a tap once and ignores the current tab', (tester) async {
    final taps = <int>[];
    var selected = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (_, setState) => page(
          selected: selected,
          onSelect: (i) => setState(() {
            taps.add(i);
            selected = i;
          }),
        ),
      ),
    );
    await tester.tap(find.text('Tab 0'));
    await tester.tap(find.text('Tab 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(controller(tester).animation!.value, inExclusiveRange(0, 2));
    await tester.pumpAndSettle();
    expect(taps, [2]);
    expect(controller(tester).index, 2);
  });

  testWidgets('slides back when the change is refused', (tester) async {
    await tester.pumpWidget(page(selected: 0, onSelect: (_) {}));
    await tester.tap(find.text('Tab 1'));
    await tester.pumpAndSettle();
    expect(controller(tester).index, 0);
  });

  testWidgets('follows a selection and a tab count set from outside', (
    tester,
  ) async {
    await tester.pumpWidget(page(selected: 0, onSelect: (_) {}));
    await tester.pumpWidget(page(selected: 2, onSelect: (_) {}));
    await tester.pumpAndSettle();
    expect(controller(tester).index, 2);

    await tester.pumpWidget(page(selected: 1, count: 2, onSelect: (_) {}));
    await tester.pumpAndSettle();
    expect(controller(tester).index, 1);
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(Tab).first).height,
      greaterThanOrEqualTo(44),
    );
  });
}
