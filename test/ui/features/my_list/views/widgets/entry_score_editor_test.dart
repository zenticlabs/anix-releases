import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_score_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maxScoreFor follows the AniList score format', () {
    expect(EntryScoreEditor.maxScoreFor('POINT_100'), 100);
    expect(EntryScoreEditor.maxScoreFor('POINT_10_DECIMAL'), 10);
    expect(EntryScoreEditor.maxScoreFor('POINT_10'), 10);
    expect(EntryScoreEditor.maxScoreFor('POINT_5'), 5);
    expect(EntryScoreEditor.maxScoreFor('POINT_3'), 3);
  });

  double? reported;
  Future<void> pump(WidgetTester tester, String format, double score) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EntryScoreEditor(
              scoreFormat: format,
              score: score,
              onChanged: (v) => reported = v,
            ),
          ),
        ),
      );

  testWidgets('steps by the format step and stops at the bounds', (
    tester,
  ) async {
    await pump(tester, 'POINT_10_DECIMAL', 7.5);
    expect(find.text('7.5'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.add));
    expect(reported, 8);
    await tester.tap(find.byIcon(AppIcons.minus));
    expect(reported, 7);

    reported = null;
    await pump(tester, 'POINT_5', 5);
    expect(find.byIcon(AppIcons.star), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.add));
    expect(reported, isNull, reason: 'already the top score');
  });

  testWidgets('typing a decimal score through the value', (tester) async {
    await pump(tester, 'POINT_10_DECIMAL', 0);
    await tester.tap(find.text('No score'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '8,7');
    await tester.tap(find.text('Set'));
    await tester.pumpAndSettle();
    expect(reported, 8.7);
  });
}
