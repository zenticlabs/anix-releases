import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/profile_stats_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

void main() {
  test(
    'ProfileStatsAnalytics computes stacked score buckets, hot takes, source and genre radar',
    () {
      final entries = [
        statsEntry(
          id: 1,
          title: 'DBGT',
          status: MediaListStatus.completed,
          score: 9.5,
          averageScore: 62,
          source: 'ORIGINAL',
          genres: const ['Action', 'Adventure'],
        ),
        statsEntry(
          id: 2,
          title: 'Show B',
          status: MediaListStatus.dropped,
          score: 4.0,
          averageScore: 81,
          source: 'VIDEO_GAME',
          genres: const ['Action', 'Drama'],
        ),
        statsEntry(
          id: 3,
          title: 'Show C',
          status: MediaListStatus.current,
          score: 8.2,
          averageScore: 80,
          source: 'VISUAL_NOVEL',
          genres: const ['Drama', 'Mystery'],
        ),
        statsEntry(
          id: 4,
          title: 'Unscored Show',
          status: MediaListStatus.planning,
          score: 0,
          averageScore: 78,
          genres: const ['Action', 'Fantasy'],
        ),
      ];

      final buckets = ProfileStatsAnalytics.buildScoreBuckets(
        apiScores: const [],
        entries: entries,
        scoreFormat: 'POINT_10_DECIMAL',
      );
      expect(buckets, hasLength(10));
      expect(buckets.first.bucket, 10);
      expect(buckets.last.bucket, 1);

      final b9 = buckets.firstWhere((b) => b.bucket == 9);
      expect(b9.totalCount, 1);
      expect(b9.statusCounts[MediaListStatus.completed], 1);

      final b4 = buckets.firstWhere((b) => b.bucket == 4);
      expect(b4.totalCount, 1);
      expect(b4.statusCounts[MediaListStatus.dropped], 1);

      final hotTakes = ProfileStatsAnalytics.computeHotTakes(
        entries: entries,
        scoreFormat: 'POINT_10_DECIMAL',
      );
      expect(hotTakes.lovedMore.map((h) => h.entry.media.title.userPreferred), [
        'DBGT',
      ]);
      expect(hotTakes.likedLess.map((h) => h.entry.media.title.userPreferred), [
        'Show B',
      ]);

      // Verify strict >= 3.1 (31.0) delta + verdict coherence without weak fallback
      final strictEntries = [
        statsEntry(
          id: 10,
          title: 'Small Pos Gap',
          status: MediaListStatus.completed,
          score: 8.9,
          averageScore: 80, // +0.9 -> excluded
        ),
        statsEntry(
          id: 11,
          title: 'Near Threshold Pos',
          status: MediaListStatus.completed,
          score: 9.0,
          averageScore: 60, // +3.0 -> excluded (< 3.1)
        ),
        statsEntry(
          id: 12,
          title: 'Incoherent Pos',
          status: MediaListStatus.completed,
          score: 5.5,
          averageScore: 20, // +3.5 but user < 7.0 -> excluded
        ),
        statsEntry(
          id: 13,
          title: 'Incoherent Neg',
          status: MediaListStatus.dropped,
          score: 2.5,
          averageScore: 60, // -3.5 but community < 6.5 -> excluded
        ),
        statsEntry(
          id: 14,
          title: 'Exact 3.1 Pos',
          status: MediaListStatus.completed,
          score: 9.1,
          averageScore: 60, // +3.1 and user >= 7.0 -> included
        ),
      ];
      final strictHotTakes = ProfileStatsAnalytics.computeHotTakes(
        entries: strictEntries,
        scoreFormat: 'POINT_10_DECIMAL',
      );
      expect(
        strictHotTakes.lovedMore.map((h) => h.entry.media.title.userPreferred),
        ['Exact 3.1 Pos'],
      );
      expect(strictHotTakes.likedLess, isEmpty);

      final sources = ProfileStatsAnalytics.buildSourceStats(
        entries: [
          ...entries,
          // Planned titles aren't watched yet.
          statsEntry(
            id: 99,
            title: 'Planned',
            status: MediaListStatus.planning,
            score: 0,
            averageScore: 0,
            source: 'VIDEO_GAME',
          ),
        ],
        scoreFormat: 'POINT_10_DECIMAL',
      );
      expect(sources.firstWhere((a) => a.key == 'GAME_VN').count, 2);
    },
  );

  test(
    'ProfileStatsAnalytics.resolveStats fills empty manga API statuses/formats and zero stats from entries',
    () {
      final dandadan = Media.fromJson({
        'id': 132029,
        'type': 'MANGA',
        'format': 'MANGA',
        'source': 'ORIGINAL',
        'averageScore': 82,
        'genres': [
          'Action',
          'Comedy',
          'Drama',
          'Romance',
          'Sci-Fi',
          'Supernatural',
        ],
        'startDate': {'year': 2021},
        'title': {'userPreferred': 'Dandadan'},
      });
      expect(dandadan.startYear, 2021);
      expect(dandadan.releaseYear, 2021);

      final mangaEntries = [
        MediaListEntry(
          id: 577437133,
          mediaId: 132029,
          status: MediaListStatus.current,
          score: 10,
          progress: 184,
          progressVolumes: 12,
          media: dandadan,
        ),
      ];

      // Case 1: Real AniList animefan response where statuses & formats are []
      const partialApiStats = MediaStatsSummary(
        count: 1,
        meanScore: 100,
        chaptersRead: 184,
        genres: [
          GenreStat(
            genre: 'Action',
            count: 1,
            meanScore: 100,
            chaptersRead: 184,
          ),
        ],
        scores: [ScoreStat(score: 100, count: 1, chaptersRead: 184)],
        releaseYears: [
          ReleaseYearStat(
            releaseYear: 2021,
            count: 1,
            meanScore: 100,
            chaptersRead: 184,
          ),
        ],
      );

      final resolvedPartial = ProfileStatsAnalytics.resolveStats(
        apiStats: partialApiStats,
        entries: mangaEntries,
        scoreFormat: 'POINT_10_DECIMAL',
        mediaType: MediaType.manga,
      );
      expect(resolvedPartial.count, 1);
      expect(resolvedPartial.statuses.map((s) => s.status), ['CURRENT']);
      expect(resolvedPartial.statuses.first.chaptersRead, 184);
      expect(resolvedPartial.formats.map((f) => f.format), ['MANGA']);
      expect(resolvedPartial.genres.map((g) => g.genre), ['Action']);

      // Case 2: Completely empty API manga stats + populated entries
      final resolvedFullFallback = ProfileStatsAnalytics.resolveStats(
        apiStats: const MediaStatsSummary(),
        entries: mangaEntries,
        scoreFormat: 'POINT_10_DECIMAL',
        mediaType: MediaType.manga,
      );
      expect(resolvedFullFallback.count, 1);
      expect(resolvedFullFallback.chaptersRead, 184);
      expect(resolvedFullFallback.volumesRead, 12);
      expect(resolvedFullFallback.meanScore, 100);
      expect(resolvedFullFallback.statuses.first.status, 'CURRENT');
      expect(resolvedFullFallback.formats.first.format, 'MANGA');
      expect(resolvedFullFallback.genres, hasLength(6));
      expect(resolvedFullFallback.scores.first.score, 100);
      expect(resolvedFullFallback.releaseYears.first.releaseYear, 2021);
    },
  );

  group('statistics AniList has not worked out again yet', () {
    List<MediaListEntry> list(int completed) => [
      for (var i = 1; i <= completed; i++)
        MediaListEntry(
          id: i,
          mediaId: i,
          status: MediaListStatus.completed,
          score: 8,
          progress: 12,
          media: Media.fromJson({
            'id': i,
            'type': 'ANIME',
            'format': 'TV',
            'duration': 20,
            'genres': ['Drama'],
          }),
        ),
      MediaListEntry(
        id: 900,
        mediaId: 900,
        status: MediaListStatus.planning,
        score: 0,
        progress: 0,
        media: Media.fromJson({'id': 900, 'type': 'ANIME'}),
      ),
    ];
    MediaStatsSummary resolve(MediaStatsSummary api, int completed) =>
        ProfileStatsAnalytics.resolveStats(
          apiStats: api,
          entries: list(completed),
          scoreFormat: 'POINT_10',
          mediaType: MediaType.anime,
        );

    test('after an import, the list itself is counted', () {
      const old = MediaStatsSummary(
        count: 2,
        episodesWatched: 2,
        minutesWatched: 52,
        genres: [GenreStat(genre: 'Action', count: 2)],
      );
      final stats = resolve(old, 30);
      expect(stats.count, 30);
      expect(stats.episodesWatched, 360);
      expect(stats.minutesWatched, 7200);
      expect(stats.meanScore, 80);
      expect(stats.genres.single.genre, 'Drama');
      expect(stats.statuses.map((s) => s.status), ['COMPLETED', 'PLANNING']);
    });

    test('a title or two more leave the numbers to AniList', () {
      const api = MediaStatsSummary(count: 29, episodesWatched: 400);
      final stats = resolve(api, 30);
      expect(stats.count, 29);
      expect(stats.episodesWatched, 400);
    });
  });

  test('planned titles count only among the statuses', () {
    MediaListEntry entry(int id, MediaListStatus status) => MediaListEntry(
      id: id,
      mediaId: id,
      status: status,
      score: 0,
      progress: 0,
      media: Media.fromJson({
        'id': id,
        'type': 'ANIME',
        'format': status == MediaListStatus.planning ? 'MOVIE' : 'TV',
        'genres': [status.apiValue],
        'startDate': {'year': 2000 + id},
      }),
    );
    final stats = ProfileStatsAnalytics.resolveStats(
      apiStats: const MediaStatsSummary(),
      entries: [
        entry(1, MediaListStatus.current),
        entry(2, MediaListStatus.planning),
        entry(3, MediaListStatus.planning),
      ],
      scoreFormat: 'POINT_10',
      mediaType: MediaType.anime,
    );
    expect(stats.count, 1);
    expect(stats.formats.map((f) => f.format), ['TV']);
    expect(stats.genres.map((g) => g.genre), ['CURRENT']);
    expect(stats.releaseYears.map((y) => y.releaseYear), [2001]);
    expect(stats.statuses.map((s) => (s.status, s.count)), [
      ('PLANNING', 2),
      ('CURRENT', 1),
    ]);
  });
}
