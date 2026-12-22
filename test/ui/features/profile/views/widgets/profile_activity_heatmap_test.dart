import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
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
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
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
}
