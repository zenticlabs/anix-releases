import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_cell.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/my_list_screen.dart';

List<MediaListEntry> _watching(int count) => [
  for (var id = 1; id <= count; id++)
    myListEntry(id, 'Title $id', MediaListStatus.current, score: 8),
];

Finder _cell(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(MyListCell));

/// The left of the foot of the cover of [name]: far from the plus.
Offset _foot(WidgetTester tester, String name) {
  final cover = find.descendant(
    of: _cell(name),
    matching: find.byType(AspectRatio),
  );
  return tester.getBottomLeft(cover.first) + const Offset(20, -20);
}

String _nameAt(WidgetTester tester, int index) => tester
    .widgetList<MyListCell>(find.byType(MyListCell))
    .elementAt(index)
    .name;

void main() {
  testWidgets('three covers in a line, under the one to go on from', (
    tester,
  ) async {
    await pumpMyList(tester, entries: _watching(7), layout: ListViewMode.grid);
    expect(find.byType(MyListRow), findsNWidgets(7));
    expect(find.byType(MyListCell), findsNWidgets(6));
    final tops = [
      for (var i = 0; i < 6; i++)
        tester.getTopLeft(find.byType(MyListCell).at(i)).dy,
    ];
    expect(tops.toSet().length, 2);
    expect(tops[0], tops[2]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('one tap on the foot marks an episode, and Undo is the name', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: _watching(5),
      layout: ListViewMode.grid,
    );
    final name = _nameAt(tester, 1);
    final id = int.parse(name.split(' ').last);
    await tester.tapAt(_foot(tester, name));
    await tester.pump(const Duration(milliseconds: 600));
    expect(
      find.descendant(of: _cell(name), matching: find.text('4')),
      findsOneWidget,
    );
    final undo = find.descendant(of: _cell(name), matching: find.text('Undo'));
    expect(
      tester.getTopLeft(undo).dy,
      greaterThan(_foot(tester, name).dy + 20),
    );
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(vm.findEntry(id)!.progress, 3);
    expect(undo, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finished title leaves no hole', (tester) async {
    final entries = [
      for (final entry in _watching(6))
        entry.mediaId == 3 ? entry.copyWith(progress: 11) : entry,
    ];
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: entries,
      layout: ListViewMode.grid,
    );
    final before = find.byType(MyListCell).evaluate().length;
    await tester.tapAt(_foot(tester, 'Title 3'));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(vm.findEntry(3)!.status, MediaListStatus.completed);
    expect(find.byType(MyListCell), findsNWidgets(before - 1));
    final cells = find.byType(MyListCell);
    expect(
      tester.getTopLeft(cells.at(2)).dy,
      tester.getTopLeft(cells.at(0)).dy,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing to mark, no button', (tester) async {
    await pumpMyList(
      tester,
      entries: [
        myListEntry(1, 'Trigun', MediaListStatus.completed, score: 7),
        myListEntry(2, 'Monster', MediaListStatus.completed),
      ],
      layout: ListViewMode.grid,
    ).then((screen) => screen.vm.setSelectedStatus(MediaListStatus.completed));
    await tester.pumpAndSettle();
    expect(find.byType(MyListCell), findsNWidgets(2));
    expect(find.byType(MyListStepButton), findsNothing);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('12 ep'), findsOneWidget);
  });

  testWidgets('every layout and list holds large text', (tester) async {
    for (final layout in ListViewMode.values) {
      final (:vm, repo: _, explored: _) = await pumpMyList(
        tester,
        entries: [
          ..._watching(5),
          for (final (i, status) in MediaListStatus.values.indexed)
            for (var n = 0; n < 4; n++)
              myListEntry(
                100 + i * 10 + n,
                'A long name of a title of ${status.name} Season $n',
                status,
                score: n.toDouble(),
              ),
        ],
        layout: layout,
        textScale: 1.6,
      );
      for (final status in [...MediaListStatus.values, null]) {
        vm.setSelectedStatus(status);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$layout $status');
      }
      // From one layout to another too.
      vm.setViewMode(ListViewMode.values[(layout.index + 1) % 3]);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
