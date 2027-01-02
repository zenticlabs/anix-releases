import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_arrival.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget page({bool isStill = false, int covers = 2}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: isStill),
      child: MyListArrival(
        child: Column(
          children: [
            const Text('name'),
            for (var i = 0; i < covers; i++)
              const MediaCover(imageUrl: null, width: 100, height: 140),
          ],
        ),
      ),
    ),
  );

  double shown(WidgetTester tester) => tester
      .widget<Opacity>(
        find.ancestor(of: find.text('name'), matching: find.byType(Opacity)),
      )
      .opacity;

  testWidgets('the covers come into their places, then the page', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    await tester.pump();
    expect(find.byType(MediaCover), findsNWidgets(4));
    expect(shown(tester), 0);
    await tester.pump(const Duration(milliseconds: 499));
    expect(
      tester.getTopLeft(find.byType(MediaCover).at(2)),
      offsetMoreOrLessEquals(
        tester.getTopLeft(find.byType(MediaCover).first),
        epsilon: 1,
      ),
    );
    await tester.pumpAndSettle();
    expect(shown(tester), 1);
    expect(find.byType(MediaCover), findsNWidgets(2));
  });

  testWidgets('with no cover or reduced motion it is just there', (
    tester,
  ) async {
    await tester.pumpWidget(page(covers: 0));
    await tester.pump();
    expect(shown(tester), 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page(isStill: true));
    await tester.pump();
    expect(shown(tester), 1);
    expect(find.byType(MediaCover), findsNWidgets(2));
  });
}
