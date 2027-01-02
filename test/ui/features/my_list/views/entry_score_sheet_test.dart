import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/my_list/views/entry_score_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_samples.dart';

void main() {
  late Future<double?> result;

  Future<void> open(
    WidgetTester tester, {
    required String format,
    double score = 0,
  }) async {
    await tester.pumpWidget(
      openerForTest(
        (context) => result = showEntryScoreSheet(
          context,
          title: 'Frieren',
          scoreFormat: format,
          score: score,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('a number is slid to, or stepped to', (tester) async {
    await open(tester, format: 'POINT_10_DECIMAL');
    expect(find.text('No score'), findsOneWidget);
    expect(find.text('Remove score'), findsNothing);
    await tester.tap(find.byType(Slider));
    await tester.pump();
    expect(find.text('5.0'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.add));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await result, 5.5);
  });

  testWidgets('stars and faces are tapped', (tester) async {
    await open(tester, format: 'POINT_5', score: 2);
    expect(find.byIcon(AppIcons.star), findsNWidgets(2));
    await tester.tap(find.byTooltip('4 / 5'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await result, 4);

    await open(tester, format: 'POINT_3', score: 3);
    await tester.tap(find.text('Remove score'));
    await tester.pumpAndSettle();
    expect(await result, 0);
  });
}
