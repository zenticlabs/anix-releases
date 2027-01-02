import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_filter_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_key.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_samples.dart';

Future<MyListViewModel> _open(
  WidgetTester tester, {
  Map<int, Set<String>>? tags = const {},
}) async {
  final vm = (await tester.runAsync(() => myListWithThreeEntries(tags: tags)))!;
  // At 1.6x text, as every sheet opened by it.
  await tester.pumpWidget(
    openerForTest(
      (context) => showMyListFilterSheet(
        context: context,
        list: vm,
        type: MediaType.anime,
        sorts: vm.sortOptions,
        hasLayouts: true,
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return vm;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('the order and its direction change the list at once', (
    tester,
  ) async {
    final vm = await _open(tester);
    expect(find.text('Latest'), findsOneWidget);
    expect(find.text('Oldest'), findsOneWidget);
    await _tap(tester, find.text('Updated'));
    await _tap(tester, find.text('Remaining'));
    expect(vm.sortOption, ListSortOption.remaining);
    // Back at the fields, with this order's own words.
    expect(vm.sortAscending, isTrue);
    await _tap(tester, find.text('Most'));
    expect(vm.sortAscending, isFalse);
    // The side already picked, and the order already picked, change nothing.
    await _tap(tester, find.text('Most'));
    expect(vm.sortAscending, isFalse);
    await _tap(tester, find.text('Remaining'));
    await _tap(tester, find.text('Remaining'));
    expect(vm.sortAscending, isFalse);
    // The worst picks first would help nobody.
    await _tap(tester, find.text('Remaining'));
    await _tap(tester, find.text('Recommended'));
    expect(vm.sortOption, ListSortOption.recommended);
    expect(find.text('Latest'), findsNothing);
    // Only the layout's is left.
    expect(find.byType(MyListKey), findsOneWidget);
  });

  testWidgets('a genre is wanted or left out, and its field clears it', (
    tester,
  ) async {
    final vm = await _open(tester);
    await _tap(tester, find.bySemanticsLabel(RegExp('^Genres')));
    await _tap(tester, find.text('Horror'));
    expect(vm.genreFilters, {'Horror'});
    expect(find.text('Show 1 title'), findsOneWidget);
    await _tap(tester, find.text('Horror'));
    expect(vm.hasActiveFilters, isFalse);
    await _tap(tester, find.text('Exclude'));
    await _tap(tester, find.text('Horror'));
    expect(vm.genreFilters, isEmpty);
    expect(vm.excludedGenres, {'Horror'});
    expect(find.text('Show 2 titles'), findsOneWidget);

    // The phone's back only leaves the page inside.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('No Horror'), findsOneWidget);
    final clear = find.byTooltip('Remove Genres');
    expect(tester.getSize(clear).shortestSide, greaterThanOrEqualTo(44));
    await _tap(tester, clear);
    expect(vm.hasActiveFilters, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Sort and filter'), findsNothing);
  });

  testWidgets('a status that leaves nothing cannot be picked', (tester) async {
    final vm = await _open(tester);
    await _tap(tester, find.bySemanticsLabel(RegExp('^Status')));
    await tester.tap(find.text('New episode'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(vm.hasActiveFilters, isFalse);
    await _tap(tester, find.text('Finished'));
    expect(vm.quickFilter, ListQuickFilter.finished);
    await _tap(tester, find.text('Clear'));
    expect(vm.hasActiveFilters, isFalse);
  });

  testWidgets('tags are asked for when their page opens', (tester) async {
    final vm = await _open(
      tester,
      tags: {
        501: {'Pirates', 'Travel'},
        502: {'Travel'},
      },
    );
    await _tap(tester, find.bySemanticsLabel(RegExp('^Tags')));
    await _tap(tester, find.text('Pirates'));
    expect(vm.tagFilter, const TagFilter(included: {'Pirates'}));
    await _tap(tester, find.text('Show 1 title'));
    expect(vm.filteredEntries.map((e) => e.mediaId), [501]);
    expect(find.text('Sort and filter'), findsNothing);
  });

  testWidgets('tags that fail to load are asked for again', (tester) async {
    await _open(tester, tags: null);
    expect(find.text('Try again'), findsNothing);
    await _tap(tester, find.bySemanticsLabel(RegExp('^Tags')));
    await _tap(tester, find.text('Try again'));
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a drawing picks the layout and its name says which', (
    tester,
  ) async {
    final vm = await _open(tester);
    expect(find.text('Detailed'), findsOneWidget);
    for (final (name, mode) in [
      ('Compact', ListViewMode.compact),
      ('Grid', ListViewMode.grid),
    ]) {
      final side = find.bySemanticsLabel(name);
      expect(tester.getSize(side).shortestSide, greaterThanOrEqualTo(44));
      await _tap(tester, side);
      expect(vm.viewMode, mode);
      expect(find.text(name), findsOneWidget);
    }
    expect(vm.hasActiveFilters, isFalse);
  });
}
