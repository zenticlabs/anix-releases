import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/my_list_screen.dart';

void main() {
  testWidgets('marking an episode builds only its own row again', (
    tester,
  ) async {
    final (:vm, repo: _, explored: _) = await pumpMyList(
      tester,
      entries: [
        for (var i = 1; i <= 5; i++)
          myListEntry(i, 'Title $i', MediaListStatus.current),
      ],
    );
    final built = <int>[];
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget case MyListRowLine(:final entry)) {
        built.add(entry.mediaId);
      }
    };
    try {
      await vm.incrementProgress(vm.findEntry(3)!);
      await tester.pumpAndSettle();
    } finally {
      debugOnRebuildDirtyWidget = null;
    }
    expect(find.byType(MyListRow), findsNWidgets(5));
    expect(built.toSet(), {3});
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('a row kept as it was follows the score system', (tester) async {
    addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
    await pumpMyList(
      tester,
      entries: [myListEntry(1, 'Monster', MediaListStatus.current, score: 8.5)],
    );
    String line() => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(MyListRowLine),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data ?? text.textSpan?.toPlainText())
        .join(' ');
    final before = line();
    ScoreScale.set('POINT_100');
    await tester.pumpAndSettle();
    expect(line(), isNot(before));
  });
}
