import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_milestones_summary_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'ProfileMilestonesSummaryRow hides empty Manga block and mystery bars',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: const Scaffold(
            body: ProfileMilestonesSummaryRow(
              animeStats: MediaStatsSummary(
                count: 378,
                meanScore: 75.6,
                minutesWatched: 195984,
                episodesWatched: 6540,
              ),
              mangaStats: MediaStatsSummary(),
            ),
          ),
        ),
      );

      expect(find.text('ANIME'), findsOneWidget);
      expect(find.text('MANGA'), findsNothing);
      expect(find.textContaining('378 titles'), findsOneWidget);
      expect(find.text('136.1'), findsOneWidget);
      expect(find.textContaining('7.6'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    },
  );
}
