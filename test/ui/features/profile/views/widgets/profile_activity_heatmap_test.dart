import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_activity_heatmap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ProfileActivityHeatmap toggles day details on tap', (
    tester,
  ) async {
    final now = DateTime.now();
    final todayEpoch =
        DateTime.utc(now.year, now.month, now.day, 12).millisecondsSinceEpoch ~/
        1000;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ProfileActivityHeatmap(
            history: [
              ActivityHistoryEntry(date: todayEpoch, amount: 3, level: 3),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 recent actions'), findsOneWidget);
    expect(find.textContaining('1 active day'), findsOneWidget);

    // Tap the highlighted day cell (last column, weekday row)
    final cell = find.byKey(ValueKey('heatmap_cell_21_${now.weekday - 1}'));
    expect(cell, findsOneWidget);
    await tester.tap(cell);
    await tester.pumpAndSettle();

    expect(find.text('Today • 3 activities'), findsOneWidget);

    // Tap again to deselect and return to summary
    await tester.tap(cell);
    await tester.pumpAndSettle();

    expect(find.text('3 recent actions'), findsOneWidget);
  });

  // The clocks change inside these weeks in Europe and North America; in a
  // zone where they never do, such as Brazil's, this can't fail: run it with
  // TZ=Europe/London.
  testWidgets('a clock change moves no day out of its square', (tester) async {
    final now = DateTime(2026, 6, 10, 15);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: ProfileActivityHeatmap(
            now: now,
            history: [
              // Monday of the first week, before the clocks went forward.
              ActivityHistoryEntry(
                date: DateTime(2026, 1, 12, 9).millisecondsSinceEpoch ~/ 1000,
                amount: 7,
                level: 4,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final first = find.byKey(const ValueKey('heatmap_cell_0_0'));
    await tester.ensureVisible(first);
    await tester.pumpAndSettle();
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.text('Mon, 12/01 • 7 activities'), findsOneWidget);
  });

  testWidgets('the day after the clocks change still calls it yesterday', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          // In Europe the clocks went forward on Sunday the 29th.
          body: ProfileActivityHeatmap(
            now: DateTime(2026, 3, 30, 15),
            history: const [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('heatmap_cell_20_6')));
    await tester.pumpAndSettle();
    expect(find.text('Yesterday • no activity'), findsOneWidget);
  });
}
