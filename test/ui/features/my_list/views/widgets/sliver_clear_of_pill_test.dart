import 'package:anix/ui/features/my_list/views/widgets/sliver_clear_of_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, double cards) => tester.pumpWidget(
    MaterialApp(
      home: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: cards)),
          const SliverClearOfPill(
            covered: 84,
            child: SizedBox(key: ValueKey('last'), height: 100),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 84)),
        ],
      ),
    ),
  );
  final last = find.byKey(const ValueKey('last'), skipOffstage: false);

  testWidgets('a row with room stays right after the cards', (tester) async {
    await pump(tester, 300);
    expect(tester.getTopLeft(last).dy, 300);
  });

  testWidgets('one that would open under the button waits below the screen', (
    tester,
  ) async {
    await pump(tester, 450);
    expect(tester.getTopLeft(last).dy, 600);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    // Right after the cards again, which scrolled by 184.
    expect(tester.getTopLeft(last).dy, 450 - 184);
  });
}
