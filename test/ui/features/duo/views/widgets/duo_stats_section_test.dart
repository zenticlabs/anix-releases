import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_stats_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

MediaListEntry _entry(int id, double score) => MediaListEntry(
  id: id,
  mediaId: id,
  status: MediaListStatus.completed,
  score: score,
  progress: 12,
  media: Media(
    id: id,
    type: MediaType.anime,
    title: MediaTitle(userPreferred: 'Show $id'),
    genres: const ['Action', 'Drama', 'Comedy', 'Fantasy', 'Romance'],
  ),
);

DuoComparison _compare(List<double> mine, List<double> friend) =>
    DuoComparison.compute(
      me: const UserProfile(
        id: 1,
        name: 'me',
        animeStats: MediaStatsSummary(
          count: 134,
          meanScore: 70,
          minutesWatched: 105480,
          episodesWatched: 4346,
        ),
      ),
      // Scores out of 100, unlike mine.
      friend: const UserProfile(
        id: 2,
        name: 'a_rather_long_username',
        scoreFormat: 'POINT_100',
        animeStats: MediaStatsSummary(
          count: 88,
          meanScore: 77.4,
          minutesWatched: 54720,
          episodesWatched: 2210,
        ),
      ),
      myEntries: [for (final (i, s) in mine.indexed) _entry(i + 1, s)],
      friendEntries: [for (final (i, s) in friend.indexed) _entry(i + 1, s)],
      mediaType: MediaType.anime,
    );

void main() {
  test('DuoStats compares shares of scores and ranks the widest gaps', () {
    final stats = DuoStats.of(
      _compare([10, 8, 8, 6, 7], [60, 80, 85, 90, 0]),
      MediaType.anime,
    );

    expect(stats.scores.map((s) => s.score), [10, 9, 8, 7, 6, 5, 4, 3, 2, 1]);
    expect(stats.scores[2].mine, closeTo(2 / 5, 0.001));
    expect(stats.scores[2].friend, lessThan(0.6));
    // Half a point, the same score and a missing one don't count.
    expect(stats.disagreements.map((d) => d.media.id), [1, 4]);
    expect(stats.disagreements.first.mine, 10);
    expect(stats.disagreements.first.friend, 6);

    expect(DuoStats.of(_compare([8], [0]), MediaType.anime).scores, isEmpty);
  });

  testWidgets('shows the four blocks at 1.6x text', (tester) async {
    tester.view.physicalSize = const Size(360, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Media? opened;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 2600),
            textScaler: TextScaler.linear(1.6),
          ),
          child: Scaffold(
            body: CustomScrollView(
              slivers: [
                DuoStatsSection(
                  comparison: _compare([10, 8, 8, 6, 7], [60, 80, 85, 90, 0]),
                  type: MediaType.anime,
                  onOpenMedia: (media) => opened = media,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('1,758h'), findsOneWidget);
    expect(find.text('2,210'), findsOneWidget);
    expect(find.text('Your tastes'), findsOneWidget);
    expect(find.textContaining("You're the stricter one"), findsOneWidget);
    await tester.tap(find.text('10').first);
    await tester.pump();
    expect(find.text('Score 10'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    await tester.tap(find.text('Show 1'));
    expect(opened?.id, 1);
    expect(tester.takeException(), isNull);
  });
}
