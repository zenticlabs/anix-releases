import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/features/my_list/views/my_list_filter_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sets the layout and leaves a genre out', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    await tester.pumpWidget(
      openerForTest(
        (context) => showMyListFilterSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('List'));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Genres'),
          matching: find.byType(LabeledField),
        ),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Four genres: short enough to go without a search box.
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Horror').last);
    await tester.pump();
    await tester.tap(find.text('Horror').last);
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('without Horror'), findsOneWidget);

    await tester.tap(find.text('Show 2 titles'));
    await tester.pumpAndSettle();
    expect(vm!.viewMode, ListViewMode.grid);
    expect(vm.genreFilters, isEmpty);
    expect(vm.excludedGenres, {'Horror'});
  });

  testWidgets('applies the order and its direction', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    await tester.pumpWidget(
      openerForTest(
        (context) => showMyListFilterSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Sort and filter'), findsOneWidget);
    Future<void> pick(String label, String option) async {
      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text(label),
            matching: find.byType(LabeledField),
          ),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
    }

    await pick('Sort by', 'Remaining');
    // Two options: a tap goes to the other.
    await tester.tap(find.text('Ascending'));
    await tester.pump();
    expect(find.text('Descending'), findsOneWidget);
    // Nothing changes until it is applied.
    expect(vm!.sortOption, isNot(ListSortOption.remaining));
    await tester.tap(find.text('Show 3 titles'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(vm.sortOption, ListSortOption.remaining);
    expect(vm.sortAscending, isFalse);
  });

  Finder tagsField() => find.descendant(
    of: find.ancestor(
      of: find.text('Tags'),
      matching: find.byType(LabeledField),
    ),
    matching: find.byType(InkWell),
  );

  testWidgets('keeps the titles with a tag', (tester) async {
    final vm = await tester.runAsync(
      () => myListWithThreeEntries(
        tags: {
          501: {'Pirates', 'Travel'},
          502: {'Travel'},
        },
      ),
    );
    await tester.pumpWidget(
      openerForTest(
        (context) => showMyListFilterSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(tagsField());
    await tester.tap(tagsField());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pirates'));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Show 1 title'));
    await tester.pumpAndSettle();
    expect(vm!.tagFilter, const TagFilter(included: {'Pirates'}));
    expect(vm.hasActiveFilters, isTrue);
    expect(vm.filteredEntries.map((e) => e.mediaId), [501]);
    vm.removeTag('Pirates');
    expect(vm.hasActiveFilters, isFalse);
    expect(vm.filteredEntries, hasLength(3));
  });

  testWidgets('tags that fail to load are asked again', (tester) async {
    final vm = await tester.runAsync(() => myListWithThreeEntries(tags: null));
    await tester.pumpWidget(
      openerForTest(
        (context) => showMyListFilterSheet(context: context, viewModel: vm!),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
