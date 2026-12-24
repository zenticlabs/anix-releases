
import 'package:anix/ui/core/widgets/section_blend.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const gray = Color(0xFF808080);
  final shot = GlobalKey();

  Widget page(int section, {bool still = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(800, 600),
        disableAnimations: still,
      ),
      child: RepaintBoundary(
        key: shot,
        child: SectionBlend(
          section: section,
          // What both sections have in common, gray, around what changes.
          child: ColoredBox(
            color: gray,
            child: Center(child: Text('section $section')),
          ),
        ),
      ),
    ),
  );

  Future<int> brightness(WidgetTester tester) async {
    final page =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await page.toImage();
      final data = await image.toByteData();
      image.dispose();
      return data!;
    });
    return bytes!.getUint8(0);
  }

  testWidgets('never gets darker from one section to another', (tester) async {
    await tester.pumpWidget(page(0));
    final before = await brightness(tester);
    await tester.pumpWidget(page(1));
    // The old one is over the new one, which is already whole.
    expect(find.byType(RawImage), findsOneWidget);
    expect(find.text('section 1'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      expect(await brightness(tester), closeTo(before, 2));
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('just switches with reduced motion', (tester) async {
    await tester.pumpWidget(page(0, still: true));
    await tester.pumpWidget(page(1, still: true));
    expect(find.byType(RawImage), findsNothing);
  });
}
