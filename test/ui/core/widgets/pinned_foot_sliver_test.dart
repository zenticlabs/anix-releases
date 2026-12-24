import 'package:anix/ui/core/widgets/pinned_foot_sliver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('scrolls away down to its foot, which stays and answers', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CustomScrollView(
          controller: controller,
          slivers: [
            PinnedFootSliver(
              footExtent: 50,
              child: Column(
                children: [
                  const SizedBox(height: 300, child: Text('head')),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: const SizedBox(height: 50, child: Text('foot')),
                  ),
                ],
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 3000)),
          ],
        ),
      ),
    );
    expect(tester.getTopLeft(find.text('foot')).dy, 300);
    controller.jumpTo(120);
    await tester.pump();
    expect(tester.getTopLeft(find.text('foot')).dy, 180);
    controller.jumpTo(1500);
    await tester.pump();
    expect(tester.getTopLeft(find.text('foot')).dy, 0);
    await tester.tapAt(const Offset(400, 25));
    expect(taps, 1);
  });
}
