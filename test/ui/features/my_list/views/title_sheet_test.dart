import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/view_models/title_sheet_view_model.dart';
import 'package:anix/ui/features/my_list/views/title_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sheet_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_duel_result.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_score_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/sample_entries.dart';

typedef _Opened = ({TitleSheetViewModel sheet, List<TitleSheetExit?> exits});

/// The sheet of the first of [entries], over the others.
Future<_Opened> _open(
  WidgetTester tester,
  List<MediaListEntry> entries, {
  double textScale = 1,
  List<String> categories = const [],
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final (:vm, repo: _) = (await tester.runAsync(() => myListOf(entries)))!;
  final sheet = TitleSheetViewModel(
    entry: entries.first,
    list: vm,
    scoringCategories: categories,
  );
  addTearDown(sheet.dispose);
  final exits = <TitleSheetExit?>[];
  await tester.pumpWidget(
    wrapCardForTest(
      textScale: textScale,
      child: Builder(
        builder: (context) => TextButton(
          onPressed: () async => exits.add(
            await showMyListSheet<TitleSheetExit>(
              context,
              (_) => TitleSheet(viewModel: sheet),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return (sheet: sheet, exits: exits);
}

List<MediaListEntry> _scored() => [
  sampleEntry(progress: 12, episodes: 28, score: 9),
  for (final (i, score) in const [5.0, 7.0, 8.0, 9.0].indexed)
    statsEntry(
      id: i + 1,
      title: 'Title $score: Part',
      status: MediaListStatus.completed,
      score: score,
    ),
];

void main() {
  testWidgets('tells how far the title is and what has its score', (
    tester,
  ) async {
    final (:sheet, exits: _) = await _open(tester, _scored());
    expect(find.text('16 episodes left'), findsOneWidget);
    expect(find.text('Same as Title 9.0'), findsOneWidget);
    expect(find.byTooltip('Undo'), findsNothing);

    final place = tester.getRect(find.byType(TitleScoreStrip));
    await tester.tap(find.byTooltip('Increase: 16 episodes left'));
    await tester.pumpAndSettle();
    expect(sheet.entry.progress, 13);
    expect(find.text('15 episodes left'), findsOneWidget);
    // "Undo" moves nothing under the finger.
    expect(find.byTooltip('Undo'), findsOneWidget);
    expect(tester.getRect(find.byType(TitleScoreStrip)), place);

    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(sheet.canUndo, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the strip scores by dragging, and stops on a mark', (
    tester,
  ) async {
    final (:sheet, exits: _) = await _open(tester, _scored());
    await tester.timedDrag(
      find.byType(TitleScoreStrip),
      const Offset(TitleScoreStrip.markWidth * 2 + 20, 0),
      const Duration(seconds: 2),
    );
    await tester.pumpAndSettle();
    expect(sheet.entry.score, lessThan(9));
    expect(sheet.entry.score * 2 % 1, 0);

    // A tap at the right of the middle goes one mark up.
    final before = sheet.entry.score;
    final strip = tester.getRect(find.byType(TitleScoreStrip));
    await tester.tapAt(strip.centerRight - const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(sheet.entry.score, before + 0.5);
  });

  testWidgets('the game changes the score only once it is taken', (
    tester,
  ) async {
    final (:sheet, exits: _) = await _open(tester, _scored());
    await tester.tap(find.text('Not sure? Compare'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      if (find.byType(TitleDuelResult).evaluate().isNotEmpty) break;
      await tester.tap(find.textContaining('Frieren'));
      await tester.pumpAndSettle();
    }
    expect(
      find.text('Above Title 9.0, your best so far', findRichText: true),
      findsOneWidget,
    );
    expect(sheet.canUndo, isFalse);
    await tester.tap(find.text('Use 9.5'));
    await tester.pumpAndSettle();
    expect(sheet.entry.score, 9.5);
    expect(find.text('Not sure? Compare'), findsOneWidget);
  });

  testWidgets('without enough scores there is no game', (tester) async {
    await _open(tester, _scored().take(3).toList());
    expect(find.text('Not sure? Compare'), findsNothing);
  });

  testWidgets('removing asks for a second tap', (tester) async {
    final (sheet: _, :exits) = await _open(tester, _scored());
    await tester.tap(find.text('Dates, notes and more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from list'));
    await tester.pumpAndSettle();
    expect(exits, isEmpty);
    await tester.tap(find.text('Tap again to remove'));
    await tester.pumpAndSettle();
    expect(exits, [TitleSheetExit.remove]);
  });

  testWidgets('every page holds up in large text', (tester) async {
    await _open(
      tester,
      [
        sampleEntry(
          type: MediaType.manga,
          episodes: null,
          chapters: 140,
          progress: 27,
          score: 0,
        ),
        for (final entry in _scored().skip(1))
          entry.copyWith(
            media: Media(
              id: entry.mediaId,
              type: MediaType.manga,
              title: entry.media.title,
            ),
          ),
      ],
      textScale: 1.6,
      categories: ['Story', 'Characters'],
    );
    expect(find.text('Volumes read'), findsOneWidget);
    expect(tester.takeException(), isNull);
    for (final page in [
      'Not sure? Compare',
      'Score by category',
      'Dates, notes and more',
    ]) {
      await tester.ensureVisible(find.text(page));
      await tester.tap(find.text(page));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: page);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('every scoring system has its strip', (tester) async {
    addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
    ScoreScale.set('POINT_3');
    final (:sheet, exits: _) = await _open(tester, [
      sampleEntry(score: 2),
      sampleEntry(id: 2, score: 3),
    ]);
    final strip = tester.getRect(find.byType(TitleScoreStrip));
    await tester.tapAt(strip.centerRight - const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(sheet.entry.score, 3);
    expect(tester.takeException(), isNull);
  });
}
