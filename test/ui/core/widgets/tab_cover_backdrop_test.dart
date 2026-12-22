import 'package:anix/ui/core/widgets/tab_cover_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// How opaque the page color over the art is.
double veilOf(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .ancestor(
          of: find.byType(Placeholder, skipOffstage: false),
          matching: find.byType(DecoratedBox, skipOffstage: false),
        )
        .first,
  );
  expect(box.position, DecorationPosition.foreground);
  return (box.decoration as BoxDecoration).color!.a;
}

void main() {
  Widget backdrop({GlobalKey? anchor, bool dimmed = false}) {
    return MaterialApp(
      home: Scaffold(
        body: TabCoverBackdrop(
          picture: const Placeholder(),
          fadeEndAnchor: anchor,
          dimmed: dimmed,
          child: Column(
            children: [
              const SizedBox(height: 120),
              Expanded(key: anchor, child: const SizedBox.expand()),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('the art ends a little past the anchor', (tester) async {
    final anchor = GlobalKey();
    await tester.pumpWidget(backdrop(anchor: anchor));
    await tester.pump();
    expect(tester.getSize(find.byType(Placeholder)).height, 120 + 56);
  });

  testWidgets('without an anchor the art takes the whole height', (
    tester,
  ) async {
    await tester.pumpWidget(backdrop());
    await tester.pump();
    expect(
      tester.getSize(find.byType(Placeholder)).height,
      TabCoverBackdrop.height,
    );
  });

  testWidgets('dimmed covers most of the art', (tester) async {
    await tester.pumpWidget(backdrop(dimmed: true));
    await tester.pumpAndSettle();
    expect(veilOf(tester), closeTo(0.7, 0.01));

    await tester.pumpWidget(backdrop());
    await tester.pumpAndSettle();
    expect(veilOf(tester), 0);
  });

  testWidgets('the art comes back when a scrolled list is swapped', (
    tester,
  ) async {
    Widget page(int items) => MaterialApp(
      home: TabCoverBackdrop(
        picture: const Placeholder(),
        child: ListView(
          key: ValueKey(items),
          children: List.filled(items, const SizedBox(height: 100)),
        ),
      ),
    );
    await tester.pumpWidget(page(40));
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(veilOf(tester), 1);

    await tester.pumpWidget(page(2));
    await tester.pumpAndSettle();
    expect(veilOf(tester), 0);
  });
}
