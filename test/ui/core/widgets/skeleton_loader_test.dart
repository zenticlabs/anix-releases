import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// A page of 400 × 300 with [child] in it.
  Widget page(Widget child) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: SizedBox(width: 400, height: 300, child: child)),
  );

  testWidgets('a side that is not given takes the room there is', (
    tester,
  ) async {
    Future<Size> sizeIn(Widget Function(Widget box) layout, Widget box) async {
      await tester.pumpWidget(page(layout(box)));
      return tester.getSize(find.byType(SkeletonBox, skipOffstage: false));
    }

    Widget column(Widget box) =>
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [box]);
    Widget row(Widget box) =>
        Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [box]);
    Widget list(Widget box) => ListView(children: [box]);
    Widget ratio(Widget box) =>
        Center(child: AspectRatio(aspectRatio: 0.5, child: box));

    const both = SkeletonBox(width: 50, height: 20);
    expect(await sizeIn(column, both), const Size(50, 20));
    expect(await sizeIn(ratio, both), const Size(150, 300));
    const wide = SkeletonBox(height: 20);
    expect(await sizeIn(column, wide), const Size(400, 20));
    expect(await sizeIn(list, wide), const Size(400, 20));
    const tall = SkeletonBox(width: 50);
    expect(await sizeIn(row, tall), const Size(50, 300));
    // No end to the room: none.
    expect(await sizeIn(column, tall), const Size(50, 0));
    const any = SkeletonBox();
    expect(await sizeIn(ratio, any), const Size(150, 300));
    expect(await sizeIn(list, any), const Size(400, 0));
  });

  testWidgets('pulses between its colors without building anything', (
    tester,
  ) async {
    const base = Color(0xFF101010);
    const highlight = Color(0xFF303030);
    await tester.pumpWidget(
      page(
        const SkeletonScope(
          colors: (base: base, highlight: highlight),
          child: SkeletonBox(borderRadius: 6),
        ),
      ),
    );
    final box = find.descendant(
      of: find.byType(SkeletonBox),
      matching: find.byType(CustomPaint),
    );
    final shape = RRect.fromLTRBR(0, 0, 400, 300, const Radius.circular(6));
    expect(box, paints..rrect(rrect: shape, color: base));

    // The placeholder itself has come in by then.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    final built = <Element>[];
    debugOnRebuildDirtyWidget = (element, _) => built.add(element);
    await tester.pump(const Duration(milliseconds: 750));
    debugOnRebuildDirtyWidget = null;
    expect(box, paints..rrect(rrect: shape, color: highlight));
    expect(built, isEmpty);
  });

  testWidgets('stays still outside a scope and with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(page(const SkeletonBox()));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: page(const SkeletonScope(child: SkeletonBox())),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
