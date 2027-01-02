import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/views/widgets/finished_title_tile.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_finished_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_screen.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  Future<MyListScreen> open(
    WidgetTester tester, {
    required int finished,
    double textScale = 1,
  }) => pumpMyList(
    tester,
    textScale: textScale,
    entries: [
      for (var id = 1; id <= finished; id++) sampleEntry(id: id, progress: 13),
      sampleEntry(id: 50),
    ],
  );

  Future<void> tapAction(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Mark as completed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();
  }

  testWidgets('the picked titles are completed, the rest left for good', (
    tester,
  ) async {
    final (:vm, :repo, explored: _) = await open(tester, finished: 4);
    expect(find.text('4 titles already finished'), findsOneWidget);
    expect(find.text("They're still in Watching"), findsOneWidget);
    await tapAction(tester);

    await tester.tap(find.byType(FinishedTitleTile).at(1));
    await tester.pump();
    await tester.tap(find.text('Mark 3 as completed'));
    await tester.pumpAndSettle();

    expect(repo.moves.single.ids, [1, 3, 4]);
    expect(find.byType(FinishedTitleTile), findsNothing);
    expect(find.byType(MyListFinishedRow), findsNothing);
    expect(find.text('3 titles moved to Completed.'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('3 titles already finished'), findsOneWidget);
    expect(vm.countForStatus(MediaListStatus.completed), 0);
  });

  testWidgets('nothing picked, nothing to confirm', (tester) async {
    await open(tester, finished: 2);
    await tapAction(tester);
    await tester.tap(find.text('Clear selection'));
    await tester.pump();
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.text('Pick at least one'), findsOneWidget);
    await tester.tap(find.text('Select all'));
    await tester.pump();
    expect(find.text('Mark 2 as completed'), findsOneWidget);
  });

  testWidgets('a failure keeps the sheet and the picks', (tester) async {
    final (vm: _, :repo, explored: _) = await open(tester, finished: 2);
    repo.failingMove = 1;
    await tapAction(tester);
    await tester.tap(find.byType(FinishedTitleTile).first);
    await tester.pump();
    await tester.tap(find.text('Mark 1 as completed'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Mark 1 as completed'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 4));
    await tester.tap(find.text('Mark 1 as completed'));
    await tester.pumpAndSettle();
    expect(repo.moves.last.ids, [2]);
    expect(find.byType(FinishedTitleTile), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('a single title is completed without asking', (tester) async {
    final (vm: _, :repo, explored: _) = await open(tester, finished: 1);
    expect(find.text('1 title already finished'), findsOneWidget);
    await tapAction(tester);
    expect(repo.moves.single.ids, [1]);
    expect(find.byType(FinishedTitleTile), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 4));
  });

  testWidgets('dismissing hides the notice and changes nothing', (
    tester,
  ) async {
    final (vm: _, :repo, explored: _) = await open(tester, finished: 3);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(MyListFinishedRow), findsNothing);
    expect(repo.moves, isEmpty);
  });

  testWidgets('fits large text', (tester) async {
    await open(tester, finished: 5, textScale: 1.6);
    expect(tester.takeException(), isNull);
    await tapAction(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(FinishedTitleTile), findsWidgets);
  });
}
