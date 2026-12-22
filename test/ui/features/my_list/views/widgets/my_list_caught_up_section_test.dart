import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_caught_up_section.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  // A Thursday.
  final now = DateTime(2026, 12, 17, 9);

  MediaListEntry entry(int id, String title, {DateTime? airsAt}) =>
      MediaListEntry(
        id: id,
        mediaId: id,
        status: MediaListStatus.current,
        score: 0,
        progress: 11,
        media: Media(
          id: id,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: title),
          format: 'TV',
          nextAiringEpisode: airsAt == null
              ? null
              : AiringEpisode(
                  episode: 12,
                  airingAt: airsAt.millisecondsSinceEpoch ~/ 1000,
                ),
        ),
      );

  testWidgets('lists the titles under the day of their next episode', (
    tester,
  ) async {
    final edited = <int>[];
    final opened = <int>[];
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        // In the app it scrolls with the list.
        child: SingleChildScrollView(
          child: MyListCaughtUpSection(
            title: 'Caught up',
            now: now,
            entries: [
              entry(1, 'Apothecary', airsAt: DateTime(2026, 12, 17, 10, 5)),
              entry(2, 'Black Clover', airsAt: DateTime(2026, 12, 19, 9, 5)),
              entry(3, 'Beerus', airsAt: DateTime(2026, 12, 19, 23, 30)),
              entry(4, 'One Piece', airsAt: DateTime(2027, 1, 3, 9, 5)),
              entry(5, 'Hiatus'),
            ],
            onEdit: (e) => edited.add(e.id),
            onOpenDetails: (e) => opened.add(e.id),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    final order = [
      'Caught up',
      'Today',
      'Apothecary',
      'Saturday, 19',
      'Black Clover',
      'Beerus',
      'Sunday, January 3',
      'One Piece',
      'No date yet',
      'Hiatus',
    ];
    for (final (i, text) in order.indexed.skip(1)) {
      expect(top(text), greaterThan(top(order[i - 1])), reason: text);
    }
    // Two titles on one day share its heading.
    expect(find.textContaining('Saturday'), findsOneWidget);
    expect(find.text('Ep 12 · 10:05'), findsOneWidget);
    expect(find.text('Ep 12 · 23:30'), findsOneWidget);

    await tester.tap(find.text('Black Clover'));
    expect(edited, [2]);
    await tester.tap(find.byType(MediaCover).at(2));
    expect(opened, [3]);
  });
}
