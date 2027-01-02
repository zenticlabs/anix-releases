import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_progress.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  late List<Object> asked;
  setUp(() => asked = []);

  Future<void> pump(
    WidgetTester tester, {
    Media? media,
    MediaListEntry? entry,
    bool canUndo = false,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: textScale,
        child: MediaDetailProgress(
          media: media ?? entry!.media,
          entry: entry,
          canUndo: canUndo,
          onPickStatus: () => asked.add('lists'),
          onSetStatus: asked.add,
          onRate: () => asked.add('rate'),
          onStep: () => asked.add('step'),
          onUndo: () => asked.add('undo'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }

  Media media(Map<String, dynamic> json) => Media.fromJson({
    'id': 1,
    'type': 'ANIME',
    'status': 'FINISHED',
    'title': {'userPreferred': 'Frieren'},
    ...json,
  });

  for (final textScale in [1.0, 1.6]) {
    group('at $textScale', () {
      testWidgets('watching: what is left, the score and one more', (
        tester,
      ) async {
        await pump(tester, entry: sampleEntry(), textScale: textScale);
        expect(find.text('9 episodes to watch'), findsOneWidget);
        await tester.tap(find.text('Watching'));
        await tester.tap(find.text('Your score 8.5'));
        await tester.tap(find.byType(EntryStepButton));
        expect(asked, ['lists', 'rate', 'step']);
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('off the list: how long it is and a way in', (tester) async {
        await pump(
          tester,
          media: media({'episodes': 28}),
          textScale: textScale,
        );
        expect(find.text('28 episodes', findRichText: true), findsOneWidget);
        expect(find.text('Not on your list'), findsOneWidget);
        await tester.tap(find.text('Add'));
        expect(asked, ['lists']);
      });

      testWidgets('not out yet: when it comes', (tester) async {
        final day = DateTime.now().add(const Duration(days: 14));
        final soon = media({
          'type': 'MANGA',
          'status': 'NOT_YET_RELEASED',
          'startDate': {'year': day.year, 'month': day.month, 'day': day.day},
        });
        await pump(tester, media: soon, textScale: textScale);
        expect(find.text('Premieres in 14 days'), findsOneWidget);
        await tester.tap(find.text('Want to read'));
        expect(asked, [MediaListStatus.planning]);

        final planned = sampleEntry(
          status: MediaListStatus.planning,
          score: 0,
          progress: 0,
        ).copyWith(media: soon);
        await pump(tester, entry: planned, textScale: textScale);
        expect(find.text('Rate'), findsNothing);
        expect(find.text('Start'), findsNothing);
      });

      testWidgets('completed: when it ended, and again', (tester) async {
        await pump(
          tester,
          entry:
              sampleEntry(
                status: MediaListStatus.completed,
                progress: 13,
                score: 0,
              ).copyWith(
                repeat: 1,
                completedAt: const FuzzyDate(year: 2024, month: 3, day: 22),
              ),
          textScale: textScale,
        );
        expect(
          find.text('Finished on Mar 22, 2024 • rewatched once'),
          findsOneWidget,
        );
        expect(find.text('Rate'), findsOneWidget);
        await tester.tap(find.text('Rewatch'));
        expect(asked, [MediaListStatus.repeating]);
      });
    });
  }

  testWidgets('its button has the color of the page', (tester) async {
    await pump(tester, media: media({'episodes': 28}));
    final style = tester
        .widget<FilledButton>(find.byWidgetPredicate((w) => w is FilledButton))
        .style!;
    final page = Theme.of(tester.element(find.text('Add'))).colorScheme.primary;
    expect(style.backgroundColor!.resolve({}), page);
  });

  testWidgets('planned: not started, with the way to', (tester) async {
    await pump(
      tester,
      entry: sampleEntry(status: MediaListStatus.planning, progress: 0),
    );
    expect(find.text('Not started yet'), findsOneWidget);
    await tester.tap(find.text('Start'));
    expect(asked, [MediaListStatus.current]);
  });

  testWidgets('the undo takes the score\'s place', (tester) async {
    await pump(tester, entry: sampleEntry(), canUndo: true);
    expect(find.text('Your score 8.5'), findsNothing);
    await tester.tap(find.text('Undo'));
    expect(asked, ['undo']);
  });

  testWidgets('says how it goes when nobody knows how long it is', (
    tester,
  ) async {
    await pump(tester, media: media({'status': 'RELEASING'}));
    expect(find.text('Releasing', findRichText: true), findsOneWidget);
    await pump(
      tester,
      entry: sampleEntry(status: MediaListStatus.dropped, progress: 13),
    );
    expect(find.text("You've watched it all"), findsOneWidget);
    expect(
      tester.widget<EntryStepButton>(find.byType(EntryStepButton)).onTap,
      isNull,
    );
  });
}
