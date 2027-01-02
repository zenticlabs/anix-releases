import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_part_heading.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_screen.dart';

List<MediaListEntry> _all([MediaType type = MediaType.anime]) => [
  myListEntry(1, 'Frieren', MediaListStatus.current, type: type),
  myListEntry(2, 'Mushishi', MediaListStatus.planning, type: type),
  myListEntry(3, 'Trigun', MediaListStatus.completed, type: type, score: 7),
  myListEntry(4, 'Monster', MediaListStatus.completed, type: type, score: 10),
  myListEntry(5, 'Bleach', MediaListStatus.paused, type: type),
];

Future<void> _openParts(WidgetTester tester, MyListViewModel vm) async {
  vm.setSelectedStatus(null);
  if (vm.sortOption != ListSortOption.recommended) {
    vm.setSortOption(ListSortOption.recommended);
  }
  await tester.pumpAndSettle();
}

List<String> _headings(WidgetTester tester) => [
  for (final heading in tester.widgetList<MyListPartHeading>(
    find.byType(MyListPartHeading),
  ))
    '${heading.label} ${heading.count}',
];

double _top(WidgetTester tester, String name) =>
    tester.getTopLeft(find.text(name)).dy;

void main() {
  for (final type in MediaType.values) {
    testWidgets('All of ${type.name} is in parts only when recommended', (
      tester,
    ) async {
      final (:vm, repo: _, explored: _) = await pumpMyList(
        tester,
        entries: _all(type),
      );
      vm.setSelectedType(type);
      vm.setSelectedStatus(null);
      vm.setSortOption(ListSortOption.score);
      await tester.pumpAndSettle();
      expect(find.byType(MyListPartHeading), findsNothing);
      await _openParts(tester, vm);
      final first = type == MediaType.manga ? 'Reading' : 'Watching';
      expect(_headings(tester), [
        '$first 1',
        'Planning 1',
        'Completed 2',
        'Paused 1',
      ]);
      // The best scored first in what is finished.
      expect(_top(tester, 'Monster'), lessThan(_top(tester, 'Trigun')));
      expect(
        tester
            .widgetList<MyListRow>(find.byType(MyListRow))
            .any((row) => row.isLarge),
        isFalse,
      );
    });
  }

  testWidgets('the open tab stays in sight from one type to the other', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [..._all(), ..._all(MediaType.manga)],
    );
    vm.setSelectedStatus(null);
    await tester.pumpAndSettle();
    for (final type in ['Manga', 'Anime']) {
      await tester.tap(find.text(type));
      await tester.pumpAndSettle();
      expect(find.text('All').hitTestable(), findsOneWidget);
      expect(tester.getTopRight(find.text('All')).dx, lessThan(360));
    }
  });

  testWidgets('the name of a part opens its list', (tester) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: _all(),
    );
    await _openParts(tester, vm);
    final heading = find.widgetWithText(MyListPartHeading, 'Completed');
    expect(tester.getSize(heading).height, greaterThanOrEqualTo(44));
    await tester.tap(heading);
    await tester.pumpAndSettle();
    expect(vm.selectedStatus, MediaListStatus.completed);
  });

  testWidgets('a started title waits for its undo, then goes to its part', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      // Without Trigun, so that all of it is on screen.
      entries: [..._all()]..removeAt(2),
    );
    await _openParts(tester, vm);
    await tester.tap(myListButton('Bleach'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(vm.findEntry(5)!.status, MediaListStatus.current);
    expect(_top(tester, 'Bleach'), greaterThan(_top(tester, 'Monster')));
    expect(find.text('Undo'), findsOneWidget);

    // It is seen on its way, and the others make room.
    final before = _top(tester, 'Mushishi');
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_top(tester, 'Mushishi'), lessThan(before + 100));
    await tester.pumpAndSettle();
    expect(_top(tester, 'Bleach'), lessThan(_top(tester, 'Frieren')));
    expect(_top(tester, 'Mushishi'), greaterThan(before + 100));
    expect(_headings(tester), ['Watching 2', 'Planning 1', 'Completed 1']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a start taken back leaves the title where it was', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: _all(),
    );
    await _openParts(tester, vm);
    final before = _top(tester, 'Mushishi');
    await tester.tap(myListButton('Mushishi'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(vm.findEntry(2)!.status, MediaListStatus.planning);
    expect(_top(tester, 'Mushishi'), before);
    expect(_headings(tester).first, 'Watching 1');
  });

  testWidgets('a search counts what it finds in each part, in large type too', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: _all(),
      textScale: 1.6,
    );
    await _openParts(tester, vm);
    vm.setFilterQuery('m');
    await tester.pumpAndSettle();
    expect(_headings(tester), ['Planning 1', 'Completed 1']);
    expect(tester.takeException(), isNull);
  });
}
