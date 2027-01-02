import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/my_list_samples.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  Future<MyListViewModel> pump(
    WidgetTester tester, {
    bool isStill = false,
  }) async {
    final (:vm, repo: _) = (await tester.runAsync(
      () => myListOf([
        sampleEntry(id: 1, score: 9, genres: const ['Drama']),
        sampleEntry(id: 2, score: 8, genres: const ['Action']),
        sampleEntry(id: 3, score: 7, genres: const ['Action']),
        sampleEntry(id: 4, score: 6, genres: const ['Drama']),
      ]),
    ))!;
    vm
      ..setSelectedStatus(null)
      ..setSortOption(ListSortOption.score);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: isStill),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => MyListFollow(
              list: vm,
              child: ListView(
                children: [
                  for (final entry in vm.filteredEntries)
                    MyListFollow.row(
                      key: ValueKey(entry.mediaId),
                      child: SizedBox(
                        height: 200,
                        child: Text('${entry.mediaId}'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return vm;
  }

  void leaveOut(MyListViewModel vm, String genre) => vm.applyFilters(
    quickFilter: ListQuickFilter.all,
    excludedGenres: {genre},
    tags: vm.tagFilter,
  );

  double top(WidgetTester tester, int id) =>
      tester.getTopLeft(find.text('$id')).dy;

  testWidgets('the titles near slide to their places, from where they were', (
    tester,
  ) async {
    final vm = await pump(tester);
    expect([top(tester, 502), top(tester, 503)], [200, 400]);

    leaveOut(vm, 'Drama');
    await tester.pump();
    // The first frame still has them where they were.
    expect([top(tester, 502), top(tester, 503)], [200, 400]);
    await tester.pump(const Duration(milliseconds: 100));
    expect(top(tester, 502), inExclusiveRange(0, 200));
    await tester.pumpAndSettle();
    expect([top(tester, 502), top(tester, 503)], [0, 200]);
  });

  testWidgets('a title that was far comes up in its place', (tester) async {
    final vm = await pump(tester);
    vm.setSortOption(ListSortOption.score);
    await tester.pump();
    expect(top(tester, 504), 0);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a filter takes the list back to its top', (tester) async {
    final vm = await pump(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pumpAndSettle();
    leaveOut(vm, 'Drama');
    await tester.pump();
    // Already on its way to the top, from where it was.
    expect(top(tester, 502), 80);
    await tester.pumpAndSettle();
    expect(top(tester, 502), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with reduced motion everything is in place at once', (
    tester,
  ) async {
    final vm = await pump(tester, isStill: true);
    leaveOut(vm, 'Drama');
    await tester.pump();
    expect(top(tester, 502), 0);
  });
}
