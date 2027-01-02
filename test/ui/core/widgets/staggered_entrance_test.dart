import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Item extends StatefulWidget {
  const _Item();

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 10, height: 10);
}

void main() {
  Widget host(DateTime startedAt, {bool reduceMotion = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: StaggeredEntrance(
          index: 2,
          startedAt: startedAt,
          child: const _Item(),
        ),
      ),
    );
  }

  testWidgets('fresh items fade in and are not built again at the end', (
    tester,
  ) async {
    await tester.pumpWidget(host(DateTime.now()));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0);
    final item = tester.state(find.byType(_Item));

    await tester.pumpAndSettle();
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 1);
    expect(tester.getTopLeft(find.byType(_Item)), Offset.zero);
    expect(tester.state(find.byType(_Item)), same(item));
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
