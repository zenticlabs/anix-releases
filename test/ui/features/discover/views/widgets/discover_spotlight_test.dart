import 'package:anix/ui/features/discover/views/widgets/discover_spotlight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  final items = [for (var i = 1; i <= 7; i++) sampleEntry(id: i).media];

  Future<ValueNotifier<int>> pump(
    WidgetTester tester,
    double textScale, {
    bool visible = true,
  }) async {
    final page = ValueNotifier(0);
    addTearDown(page.dispose);
    await tester.pumpWidget(
      TickerMode(
        enabled: visible,
        child: wrapScrollableCard(
          DiscoverSpotlight(
            items: items,
            labelFor: (rank) => '#$rank this season',
            onTapMedia: (_) {},
            page: page,
          ),
          textScale: textScale,
        ),
      ),
    );
    return page;
  }

  Future<void> waitOneTurn(WidgetTester tester) async {
    await tester.pump(DiscoverSpotlight.autoAdvance);
    await tester.pump(DiscoverSpotlight.advanceDuration);
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('shows one title at a time, the next on a swipe', (tester) async {
    await pump(tester, 1);
    expect(find.text('#1 THIS SEASON'), findsOneWidget);
    expect(find.text('#2 THIS SEASON'), findsNothing);
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('#2 THIS SEASON'), findsOneWidget);
  });

  testWidgets('moves on by itself and comes back round', (tester) async {
    final page = await pump(tester, 1);
    await waitOneTurn(tester);
    expect(page.value, 1);
    for (var i = 0; i < 4; i++) {
      await waitOneTurn(tester);
    }
    expect(page.value, 0);
  });

  testWidgets('stays put out of sight (TickerMode off)', (tester) async {
    final page = await pump(tester, 1, visible: false);
    await waitOneTurn(tester);
    expect(page.value, 0);
  });

  testWidgets('a finger holds it', (tester) async {
    final page = await pump(tester, 1);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PageView)),
    );
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(DiscoverSpotlight.autoAdvance * 2);
    expect(page.value, 0);
    await gesture.moveBy(const Offset(20, 0));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(page.value, 0);
  });

  testWidgets('survives 1.6x text without overflow', (tester) async {
    await pump(tester, 1.6);
    expect(tester.takeException(), isNull);
  });
}
