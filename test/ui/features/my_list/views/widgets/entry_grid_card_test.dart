import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_grid_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

MediaListEntry _airing({required int progress, required int next}) =>
    MediaListEntry(
      id: 1,
      mediaId: 1,
      status: MediaListStatus.current,
      score: 0,
      progress: progress,
      media: Media(
        id: 1,
        type: MediaType.anime,
        title: const MediaTitle(userPreferred: 'ONE PIECE'),
        status: 'RELEASING',
        nextAiringEpisode: AiringEpisode(
          episode: next,
          airingAt:
              DateTime.now()
                  .add(const Duration(days: 3, hours: 2))
                  .millisecondsSinceEpoch ~/
              1000,
        ),
      ),
    );

void main() {
  Future<void> pump(WidgetTester tester, MediaListEntry entry) =>
      tester.pumpWidget(
        wrapCardForTest(
          child: SizedBox(
            width: 120,
            child: EntryGridCard(
              entry: entry,
              onTap: () {},
              onLongPress: () {},
            ),
          ),
        ),
      );

  testWidgets('a followed title shows its progress', (tester) async {
    await pump(tester, sampleEntry());
    expect(find.text('4 / 13'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('without a known length there is no ring', (tester) async {
    await pump(
      tester,
      sampleEntry(type: MediaType.manga, episodes: null, progress: 184),
    );
    expect(find.text('184 / ?'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('an airing title shows what is left or when the next airs', (
    tester,
  ) async {
    await pump(tester, _airing(progress: 5, next: 10));
    expect(find.text('4 to watch'), findsOneWidget);
    await pump(tester, _airing(progress: 9, next: 10));
    expect(find.text('in 3 days'), findsOneWidget);
  });

  testWidgets('a planned title shows its length, or that it is not out', (
    tester,
  ) async {
    await pump(
      tester,
      sampleEntry(status: MediaListStatus.planning, score: 0, progress: 0),
    );
    expect(find.text('13 ep'), findsOneWidget);
    expect(find.textContaining('90'), findsNothing);
    await pump(
      tester,
      sampleEntry(
        status: MediaListStatus.planning,
        progress: 0,
        mediaStatus: 'NOT_YET_RELEASED',
      ),
    );
    expect(find.text('Coming soon'), findsOneWidget);
  });

  testWidgets('a completed title shows the score, or that it was watched', (
    tester,
  ) async {
    await pump(
      tester,
      sampleEntry(status: MediaListStatus.completed, progress: 13),
    );
    expect(find.text('8.5/10'), findsOneWidget);
    await pump(
      tester,
      sampleEntry(status: MediaListStatus.completed, score: 0, progress: 13),
    );
    expect(find.text('Watched'), findsOneWidget);
  });

  testWidgets('large text fits the grid', (tester) async {
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: Builder(
          builder: (context) => GridView.builder(
            gridDelegate: EntryGridCard.gridDelegate(context),
            itemCount: 6,
            itemBuilder: (_, _) => EntryGridCard(
              entry: sampleEntry(),
              onTap: () {},
              onLongPress: () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
