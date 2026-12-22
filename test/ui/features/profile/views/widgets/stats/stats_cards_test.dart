import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_release_years_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_score_distribution_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_status_breakdown_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_top_picks_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../../helpers/pump.dart';
import '../../../../../../helpers/sample_entries.dart';

void main() {
  testWidgets(
    'Stats cards interact cleanly without overflow at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Future<void> scrollAndTap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      final entries = [
        statsEntry(
          id: 1,
          title: 'Dragon Ball GT',
          status: MediaListStatus.completed,
          score: 9.5,
          averageScore: 62,
          source: 'ORIGINAL',
          genres: const ['Action', 'Adventure', 'Comedy'],
        ),
        statsEntry(
          id: 2,
          title: 'Show Hyper Rated',
          status: MediaListStatus.dropped,
          score: 4.5,
          averageScore: 84,
          genres: const ['Action', 'Drama', 'Mystery'],
        ),
        statsEntry(
          id: 3,
          title: 'Novel Adaptation',
          status: MediaListStatus.current,
          score: 8.0,
          averageScore: 76,
          source: 'LIGHT_NOVEL',
          genres: const ['Fantasy', 'Romance', 'Comedy'],
        ),
        statsEntry(
          id: 4,
          title: 'Game Spin-off',
          status: MediaListStatus.paused,
          score: 0,
          averageScore: 71,
          source: 'VIDEO_GAME',
          genres: const ['Sci-Fi', 'Action'],
        ),
      ];

      final profile = UserProfile(
        id: 1,
        name: 'animefan',
        animeStats: const MediaStatsSummary(
          count: 134,
          meanScore: 70.0,
          minutesWatched: 105388,
          episodesWatched: 4342,
          statuses: [
            StatusStat(
              status: 'COMPLETED',
              count: 96,
              meanScore: 74.3,
              minutesWatched: 72232,
            ),
            StatusStat(
              status: 'CURRENT',
              count: 3,
              meanScore: 70.0,
              minutesWatched: 1107,
            ),
            StatusStat(
              status: 'PAUSED',
              count: 2,
              meanScore: 61.7,
              minutesWatched: 28631,
            ),
            StatusStat(
              status: 'DROPPED',
              count: 12,
              meanScore: 51.2,
              minutesWatched: 3368,
            ),
            StatusStat(status: 'PLANNING', count: 34),
          ],
          scores: [
            ScoreStat(score: 90, count: 6, minutesWatched: 10608),
            ScoreStat(score: 80, count: 14, minutesWatched: 12905),
            ScoreStat(score: 70, count: 15, minutesWatched: 6534),
          ],
          genres: [
            GenreStat(
              genre: 'Action',
              count: 105,
              meanScore: 72.4,
              minutesWatched: 98007,
            ),
            GenreStat(
              genre: 'Fantasy',
              count: 84,
              meanScore: 69.6,
              minutesWatched: 85450,
            ),
            GenreStat(
              genre: 'Adventure',
              count: 69,
              meanScore: 70.9,
              minutesWatched: 82417,
            ),
            GenreStat(
              genre: 'Comedy',
              count: 65,
              meanScore: 72.8,
              minutesWatched: 75898,
            ),
            GenreStat(
              genre: 'Drama',
              count: 55,
              meanScore: 75.6,
              minutesWatched: 60946,
            ),
            GenreStat(
              genre: 'Mystery',
              count: 18,
              meanScore: 68.2,
              minutesWatched: 6675,
            ),
          ],
          formats: [
            FormatStat(format: 'TV', count: 107),
            FormatStat(format: 'MOVIE', count: 14),
          ],
          lengths: [
            LengthStat(
              length: '1',
              count: 16,
              meanScore: 68.0,
              minutesWatched: 1591,
            ),
            LengthStat(
              length: '7-16',
              count: 76,
              meanScore: 67.4,
              minutesWatched: 23590,
            ),
            LengthStat(
              length: '17-28',
              count: 27,
              meanScore: 74.8,
              minutesWatched: 15398,
            ),
          ],
          releaseYears: [
            ReleaseYearStat(
              releaseYear: 1995,
              count: 1,
              meanScore: 90.0,
              minutesWatched: 600,
            ),
            ReleaseYearStat(
              releaseYear: 2018,
              count: 6,
              meanScore: 70.0,
              minutesWatched: 1828,
            ),
            ReleaseYearStat(
              releaseYear: 2021,
              count: 10,
              meanScore: 65.0,
              minutesWatched: 2534,
            ),
            ReleaseYearStat(
              releaseYear: 2023,
              count: 17,
              meanScore: 70.8,
              minutesWatched: 5884,
            ),
            ReleaseYearStat(
              releaseYear: 2024,
              count: 12,
              meanScore: 81.3,
              minutesWatched: 5881,
            ),
          ],
          studios: [
            StudioStat(studioId: 1, name: 'MAPPA', count: 13, meanScore: 80.8),
            StudioStat(
              studioId: 2,
              name: 'Madhouse',
              count: 12,
              meanScore: 81.7,
            ),
            StudioStat(studioId: 3, name: 'Bones', count: 10, meanScore: 79.4),
            StudioStat(
              studioId: 4,
              name: 'A-1 Pictures',
              count: 9,
              meanScore: 78.3,
            ),
            StudioStat(
              studioId: 5,
              name: 'Kyoto Animation',
              count: 8,
              meanScore: 85.1,
            ),
            StudioStat(
              studioId: 6,
              name: 'Ufotable',
              count: 7,
              meanScore: 84.0,
            ),
            StudioStat(
              studioId: 7,
              name: 'Wit Studio',
              count: 6,
              meanScore: 82.4,
            ),
          ],
        ),
      );

      Media? tappedMedia;
      await tester.pumpWidget(
        wrapScrollableCard(
          textScale: 1.6,
          profileStatsCards(
            profile: profile,
            statsType: MediaType.anime,
            entries: entries,
            onTapMedia: (m) => tappedMedia = m,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Status: the legend selects what the line below reads.
      expect(find.text('List Status'), findsOneWidget);
      expect(find.text('65% of the list'), findsOneWidget);
      expect(find.text('1,204h'), findsOneWidget);
      await scrollAndTap(find.text('Dropped'));
      expect(find.text('8% of the list'), findsOneWidget);
      expect(find.text('5.1'), findsOneWidget);

      final statusCard = find.byType(ProfileStatusBreakdownCard);
      Finder inCard(Finder card, Finder matching) =>
          find.descendant(of: card, matching: matching);
      await scrollAndTap(inCard(statusCard, find.text('See all')));
      expect(find.text('1,204h'), findsOneWidget);
      expect(find.text('5.1'), findsOneWidget);
      expect(find.text('8% of the list'), findsNothing);
      await scrollAndTap(inCard(statusCard, find.text('Show less')));
      expect(find.text('8% of the list'), findsOneWidget);

      // Scores: the most common one, then the tapped one.
      expect(find.text('Score Distribution'), findsOneWidget);
      final scoresCard = find.byType(ProfileScoreDistributionCard);
      await scrollAndTap(
        find.descendant(of: scoresCard, matching: find.text('9')),
      );
      expect(find.text('Score 9'), findsOneWidget);
      expect(
        find.descendant(
          of: scoresCard,
          matching: find.textContaining('Completed 1'),
        ),
        findsOneWidget,
      );

      await scrollAndTap(inCard(scoresCard, find.text('See all')));
      expect(find.text('Score 9'), findsNothing);
      for (final header in ['Completed', 'Dropped', 'Total']) {
        expect(inCard(scoresCard, find.text(header)), findsOneWidget);
      }
      expect(tester.takeException(), isNull);

      // Top picks: each tab has its own chart; tapping an item reads it.
      expect(find.text('What you watch most'), findsNWidgets(2));
      await scrollAndTap(find.text('Drama'));
      expect(find.text('Highest mean score'), findsOneWidget);
      expect(find.text('7.6'), findsOneWidget);
      await scrollAndTap(find.text('Source'));
      expect(find.text('Drama'), findsNothing);
      expect(find.text('Light Novel'), findsWidgets);
      await scrollAndTap(find.text('Formats'));
      expect(find.text('88%'), findsOneWidget);
      await scrollAndTap(find.text('Movie'));
      expect(find.text('12%'), findsOneWidget);
      await scrollAndTap(find.text('Studios'));
      await scrollAndTap(find.text('Wit Studio'));
      expect(find.text('No. 7 by titles'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final picksCard = find.byType(ProfileTopPicksCard);
      await scrollAndTap(inCard(picksCard, find.text('See all')));
      expect(find.text('No. 7 by titles'), findsNothing);
      expect(inCard(picksCard, find.text('Mean score')), findsOneWidget);
      // 81.7 and 82.4 both read 8.2 out of 10.
      expect(inCard(picksCard, find.text('8.2')), findsNWidgets(2));
      expect(tester.takeException(), isNull);

      // You vs. most people
      expect(find.text('You vs. most people'), findsOneWidget);
      await scrollAndTap(find.text('Dragon Ball GT'));
      expect(tappedMedia?.title.userPreferred, 'Dragon Ball GT');
      await scrollAndTap(find.text('Most liked more'));
      expect(find.text('Show Hyper Rated'), findsOneWidget);

      // Release years: the peak, then the touched year.
      expect(find.text('Release Years'), findsOneWidget);
      expect(find.text('The year with the most titles'), findsOneWidget);
      // The deepest CustomPaint is the chart (the block's Material has one).
      final chartFinder = find
          .descendant(
            of: find.byType(ProfileReleaseYearsCard),
            matching: find.byType(CustomPaint),
          )
          .last;
      await tester.ensureVisible(chartFinder);
      await tester.pumpAndSettle();
      final box = tester.getRect(chartFinder);
      await tester.tapAt(Offset(box.left + 40, box.center.dy));
      await tester.pumpAndSettle();
      expect(find.text('No. 5 by titles'), findsOneWidget);
      final yearsCard = find.byType(ProfileReleaseYearsCard);
      await scrollAndTap(inCard(yearsCard, find.text('See all')));
      expect(inCard(yearsCard, find.text('2023')), findsWidgets);
      expect(inCard(yearsCard, find.text('Hours')), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}
