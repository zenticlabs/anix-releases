import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_stats_tab_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  testWidgets(
    'the Stats tab renders manga stats from entries when API statuses and formats are empty at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mangaEntries = [
        MediaListEntry(
          id: 1,
          mediaId: 132029,
          status: MediaListStatus.current,
          score: 10,
          progress: 184,
          progressVolumes: 10,
          media: const Media(
            id: 132029,
            type: MediaType.manga,
            format: 'MANGA',
            source: 'ORIGINAL',
            averageScore: 82,
            startYear: 2021,
            genres: ['Action', 'Comedy', 'Sci-Fi'],
            title: MediaTitle(userPreferred: 'Dandadan'),
          ),
        ),
        MediaListEntry(
          id: 2,
          mediaId: 30013,
          status: MediaListStatus.completed,
          score: 9.5,
          progress: 656,
          progressVolumes: 64,
          media: const Media(
            id: 30013,
            type: MediaType.manga,
            format: 'MANGA',
            source: 'ORIGINAL',
            averageScore: 88,
            startYear: 1998,
            genres: ['Action', 'Adventure', 'Drama'],
            title: MediaTitle(userPreferred: 'Vagabond'),
          ),
        ),
        MediaListEntry(
          id: 3,
          mediaId: 30002,
          status: MediaListStatus.paused,
          score: 9.0,
          progress: 375,
          progressVolumes: 41,
          media: const Media(
            id: 30002,
            type: MediaType.manga,
            format: 'NOVEL',
            source: 'LIGHT_NOVEL',
            averageScore: 85,
            startYear: 2014,
            genres: ['Fantasy', 'Drama'],
            title: MediaTitle(userPreferred: 'Berserk LN'),
          ),
        ),
      ];

      const profile = UserProfile(
        id: 8106793,
        name: 'animefan',
        animeStats: MediaStatsSummary(
          count: 134,
          meanScore: 70,
          minutesWatched: 100000,
          episodesWatched: 4000,
        ),
        mangaStats: MediaStatsSummary(
          count: 3,
          meanScore: 95.0,
          chaptersRead: 1215,
          volumesRead: 115,
          genres: [
            GenreStat(
              genre: 'Action',
              count: 2,
              meanScore: 97.5,
              chaptersRead: 840,
            ),
            GenreStat(
              genre: 'Drama',
              count: 2,
              meanScore: 92.5,
              chaptersRead: 1031,
            ),
            GenreStat(
              genre: 'Comedy',
              count: 1,
              meanScore: 100,
              chaptersRead: 184,
            ),
          ],
          scores: [
            ScoreStat(score: 100, count: 1, chaptersRead: 184),
            ScoreStat(score: 90, count: 2, chaptersRead: 1031),
          ],
          releaseYears: [
            ReleaseYearStat(
              releaseYear: 1998,
              count: 1,
              meanScore: 95,
              chaptersRead: 656,
            ),
            ReleaseYearStat(
              releaseYear: 2014,
              count: 1,
              meanScore: 90,
              chaptersRead: 375,
            ),
            ReleaseYearStat(
              releaseYear: 2021,
              count: 1,
              meanScore: 100,
              chaptersRead: 184,
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        wrapScrollableCard(
          textScale: 1.6,
          profileStatsCards(
            profile: profile,
            statsType: MediaType.manga,
            entries: mangaEntries,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('1,215 chapters read'), findsOneWidget);
      expect(find.text('List Status'), findsOneWidget);
      expect(find.text('Score Distribution'), findsOneWidget);
      expect(find.text('What you read most'), findsOneWidget);
      expect(find.text('Source'), findsOneWidget);
      expect(find.text('Release Years'), findsOneWidget);
      expect(find.text('Formats'), findsOneWidget);
    },
  );

  testWidgets(
    'buildProfileStatsSlivers renders lazily inside CustomScrollView without exceptions',
    (tester) async {
      const profile = UserProfile(
        id: 1,
        name: 'animefan',
        animeStats: MediaStatsSummary(
          count: 10,
          meanScore: 75,
          minutesWatched: 5000,
          episodesWatched: 200,
          statuses: [
            StatusStat(
              status: 'COMPLETED',
              count: 10,
              meanScore: 75,
              minutesWatched: 5000,
            ),
          ],
          formats: [FormatStat(format: 'TV', count: 10)],
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Builder(
              builder: (context) => CustomScrollView(
                scrollCacheExtent: const ScrollCacheExtent.pixels(600),
                slivers: buildProfileStatsSlivers(
                  context: context,
                  profile: profile,
                  statsType: MediaType.anime,
                  onChangeStatsType: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('List Status'), findsOneWidget);
    },
  );

  testWidgets('a list of planned titles only still shows its statuses', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapScrollableCard(
        profileStatsCards(
          profile: const UserProfile(id: 1, name: 'animefan'),
          statsType: MediaType.anime,
          entries: [sampleEntry(status: MediaListStatus.planning)],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('List Status'), findsOneWidget);
  });
}
