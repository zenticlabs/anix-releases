import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/widgets/star_score.dart';
import 'package:anix/ui/features/discover/views/widgets/explore_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Media _media(int id, String title) => Media.fromJson({
  'id': id,
  'type': 'ANIME',
  'averageScore': 80,
  'title': {'romaji': title, 'userPreferred': title},
});

void main() {
  testWidgets('a swipe changes the title, and nothing else does', (
    tester,
  ) async {
    final opened = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 200,
            child: ExploreHero(
              title: 'Fall 2026',
              items: [
                _media(1, 'A title so long that it never fits in the line'),
                _media(2, 'Short'),
                _media(3, 'Third'),
                _media(4, 'Fourth'),
              ],
              onTapMedia: (media) => opened.add(media.id),
            ),
          ),
        ),
      ),
    );
    final place = tester.getTopRight(find.byType(StarScore));

    await tester.pump(const Duration(seconds: 30));
    expect(find.textContaining('#1 A title'), findsOneWidget);

    await tester.drag(find.byType(ExploreHero), const Offset(-120, 0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('#2 Short'), findsOneWidget);
    expect(tester.getTopRight(find.byType(StarScore)), place);

    // A swipe brings the one before, then goes round to the last.
    for (final line in ['#1 A title', '#4 Fourth']) {
      await tester.drag(find.byType(ExploreHero), const Offset(120, 0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining(line), findsOneWidget);
    }
    await tester.tap(find.text('Fall 2026'));
    expect(opened, [4]);
    await tester.pumpWidget(const SizedBox());
  });
}
