import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  testWidgets('searches a long list, includes, leaves out and clears', (
    tester,
  ) async {
    var picks = (included: <String>{}, excluded: <String>{});
    final counts = {for (var i = 0; i < 12; i++) 'Genre $i': i, 'Horror': 40};
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: StatefulBuilder(
          builder: (context, setState) => MultiPickField(
            label: 'Genres',
            options: MultiPickField.byCount(counts),
            picks: picks,
            allowExclude: true,
            searchHint: 'Search',
            onChanged: (next) => setState(() => picks = next),
          ),
        ),
      ),
    );
    expect(find.text('All'), findsOneWidget);
    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'hor');
    await tester.pump();
    expect(find.text('Genre 3'), findsNothing);
    expect(find.text('40'), findsOneWidget);

    await tester.tap(find.text('Horror').last);
    await tester.pump();
    expect(picks.included, {'Horror'});
    await tester.tap(find.text('Horror').last);
    await tester.pump();
    expect(picks.included, isEmpty);
    expect(picks.excluded, {'Horror'});
    await tester.tap(find.text('Horror').last);
    await tester.pump();
    expect(picks.excluded, isEmpty);

    await tester.tap(find.text('Horror').last);
    await tester.pump();
    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(picks.included, isEmpty);
  });

  testWidgets('a short list has no search box and no leaving out', (
    tester,
  ) async {
    var picks = (included: <String>{}, excluded: <String>{});
    await tester.pumpWidget(
      wrapCardForTest(
        child: StatefulBuilder(
          builder: (context, setState) => MultiPickField(
            label: 'Format',
            options: const [
              (value: 'TV', label: 'TV', count: null),
              (value: 'MOVIE', label: 'Movie', count: null),
            ],
            picks: picks,
            onChanged: (next) => setState(() => picks = next),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Movie').last);
    await tester.pump();
    await tester.tap(find.text('Movie').last);
    await tester.pump();
    expect(picks.included, isEmpty);
    expect(picks.excluded, isEmpty);
    await tester.tap(find.text('TV').last);
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('TV'), findsOneWidget);
  });
}
