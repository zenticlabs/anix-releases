import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget host(DateTime startedAt, {bool reduceMotion = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: StaggeredEntrance(
          index: 2,
          startedAt: startedAt,
          child: const SizedBox(width: 10, height: 10),
        ),
      ),
    );
  }

  testWidgets('fresh items fade in, then drop the wrapper', (tester) async {
    await tester.pumpWidget(host(DateTime.now()));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);

    await tester.pumpAndSettle();
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('items built after the window just appear', (tester) async {
    await tester.pumpWidget(
      host(DateTime.now().subtract(const Duration(seconds: 5))),
    );
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('reduced motion skips the animation', (tester) async {
    await tester.pumpWidget(host(DateTime.now(), reduceMotion: true));
    expect(find.byType(Opacity), findsNothing);
  });
}
