import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_suggestion_pager.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  testWidgets('swipes through the suggestions to the whole planned list', (
    tester,
  ) async {
    final page = ValueNotifier(0);
    addTearDown(page.dispose);
    var opened = 0;
    final planned = [
      for (final id in [1, 2])
        statsEntry(
          id: id,
          title: 'Title $id',
          status: MediaListStatus.planning,
          score: 0,
        ),
    ];
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: MyListSuggestionPager(
          suggestions: planned,
          plannedCount: 7,
          highlightFor: (entry) => Text(entry.media.title.userPreferred),
          onOpenPlanned: () => opened++,
          page: page,
        ),
      ),
    );
    expect(find.text('Title 1'), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    }
    expect(page.value, 2);
    expect(tester.takeException(), isNull);
    expect(find.text('Your planned titles'), findsOneWidget);
    expect(find.text('7 ready to start'), findsOneWidget);
    await tester.tap(find.text('See all'));
    expect(opened, 1);
  });
}
