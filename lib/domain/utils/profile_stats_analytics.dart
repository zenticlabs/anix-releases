import 'dart:math' as math;

import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';

class ScoreBucketBreakdown {
  const ScoreBucketBreakdown({
    required this.bucket,
    required this.totalCount,
    this.statusCounts = const {},
    this.minutesWatched = 0,
    this.chaptersRead = 0,
  });

  /// Score bucket from `10` down to `1` (representing 10..100 scale / 10).
  final int bucket;
  final int totalCount;
  final Map<MediaListStatus, int> statusCounts;
  final int minutesWatched;
  final int chaptersRead;
}

class HotTakeEntry {
  const HotTakeEntry({
    required this.entry,
    required this.userScore100,
    required this.communityScore100,
    required this.delta,
  });

  final MediaListEntry entry;
  final double userScore100;
  final int communityScore100;

  /// Signed score divergence on 0..100 scale (`userScore100 - communityScore100`).
  final double delta;
}

/// The titles of one source material ([key]: MANGA, GAME_VN…).
class SourceStat {
  const SourceStat({
    required this.key,
    required this.count,
    this.meanScore = 0,
  });

  final String key;
  final int count;

  /// On the 0..100 scale; 0 when none is scored.
  final double meanScore;
}

class ProfileStatsAnalytics {
  ProfileStatsAnalytics._();

  static int scoreToBucket(double score100) =>
      (score100 / 10.0).floor().clamp(1, 10);

  /// Builds 10 score buckets ordered `10` down to `1`.
  ///
  /// Uses [entries] when any scored entry exists so every bucket includes a
  /// status breakdown; otherwise falls back to [apiScores].
  static List<ScoreBucketBreakdown> buildScoreBuckets({
    required List<ScoreStat> apiScores,
    required List<MediaListEntry> entries,
    required String scoreFormat,
  }) {
    final scoredEntries = entries.where((e) => e.score > 0).toList();
    if (scoredEntries.isNotEmpty) {
      final byBucket = {
        for (var b = 10; b >= 1; b--) b: <MediaListStatus, int>{},
      };
      final totals = {for (var b = 10; b >= 1; b--) b: 0};
      for (final entry in scoredEntries) {
        final s100 = DuoComparison.normalizeScore(entry.score, scoreFormat);
        if (s100 <= 0) continue;
        final b = scoreToBucket(s100);
        totals[b] = (totals[b] ?? 0) + 1;
        final statusMap = byBucket[b]!;
        statusMap[entry.status] = (statusMap[entry.status] ?? 0) + 1;
      }
      return [
        for (var b = 10; b >= 1; b--)
          ScoreBucketBreakdown(
            bucket: b,
            totalCount: totals[b] ?? 0,
            statusCounts: Map.unmodifiable(byBucket[b] ?? const {}),
          ),
      ];
    }

    final counts = {for (var b = 10; b >= 1; b--) b: 0};
    final mins = {for (var b = 10; b >= 1; b--) b: 0};
    final chaps = {for (var b = 10; b >= 1; b--) b: 0};
    for (final s in apiScores) {
      if (s.score <= 0 || s.count <= 0) continue;
      final b = scoreToBucket(s.score.toDouble());
      counts[b] = (counts[b] ?? 0) + s.count;
      mins[b] = (mins[b] ?? 0) + s.minutesWatched;
      chaps[b] = (chaps[b] ?? 0) + s.chaptersRead;
    }
    return [
      for (var b = 10; b >= 1; b--)
        ScoreBucketBreakdown(
          bucket: b,
          totalCount: counts[b] ?? 0,
          minutesWatched: mins[b] ?? 0,
          chaptersRead: chaps[b] ?? 0,
        ),
    ];
  }

  static const double hotTakeMinDelta = 31.0;
  static const double hotTakeMinUserScore = 70.0;
  static const int hotTakeMinCommunityScore = 65;

  static ({List<HotTakeEntry> lovedMore, List<HotTakeEntry> likedLess})
  computeHotTakes({
    required List<MediaListEntry> entries,
    required String scoreFormat,
    int maxItems = 10,
  }) {
    final all = <HotTakeEntry>[];
    for (final entry in entries) {
      final community = entry.media.averageScore;
      if (entry.score <= 0 || community == null || community <= 0) continue;
      final userScore100 = DuoComparison.normalizeScore(
        entry.score,
        scoreFormat,
      );
      if (userScore100 <= 0) continue;
      all.add(
        HotTakeEntry(
          entry: entry,
          userScore100: userScore100,
          communityScore100: community,
          delta: userScore100 - community,
        ),
      );
    }

    final lovedMore =
        all
            .where(
              (h) =>
                  h.delta >= hotTakeMinDelta &&
                  h.userScore100 >= hotTakeMinUserScore,
            )
            .toList()
          ..sort((a, b) => b.delta.compareTo(a.delta));

    final likedLess =
        all
            .where(
              (h) =>
                  h.delta <= -hotTakeMinDelta &&
                  h.communityScore100 >= hotTakeMinCommunityScore,
            )
            .toList()
          ..sort((a, b) => a.delta.compareTo(b.delta));

    return (
      lovedMore: lovedMore.take(maxItems).toList(),
      likedLess: likedLess.take(maxItems).toList(),
    );
  }

  /// Source bucket key; views translate it with `mediaSourceLabel`.
  static String _sourceBucketFor(String rawSource) {
    return switch (rawSource) {
      'MANGA' || 'LIGHT_NOVEL' || 'ORIGINAL' || 'WEB_NOVEL' => rawSource,
      'VIDEO_GAME' || 'GAME' || 'VISUAL_NOVEL' => 'GAME_VN',
      _ => 'OTHER',
    };
  }

  static List<SourceStat> buildSourceStats({
    required List<MediaListEntry> entries,
    required String scoreFormat,
  }) {
    final counts = <String, int>{};
    final scoreSums = <String, double>{};
    final scoreCounts = <String, int>{};

    for (final entry in entries) {
      // Like AniList's own statistics, which the other breakdowns use.
      if (entry.status == MediaListStatus.planning) continue;
      final rawSource = entry.media.source?.trim();
      if (rawSource == null || rawSource.isEmpty) continue;
      final bucket = _sourceBucketFor(rawSource);
      counts[bucket] = (counts[bucket] ?? 0) + 1;
      final s100 = DuoComparison.normalizeScore(entry.score, scoreFormat);
      if (entry.score > 0 && s100 > 0) {
        scoreSums[bucket] = (scoreSums[bucket] ?? 0) + s100;
        scoreCounts[bucket] = (scoreCounts[bucket] ?? 0) + 1;
      }
    }

    return [
      for (final MapEntry(:key, value: count) in counts.entries)
        SourceStat(
          key: key,
          count: count,
          meanScore: (scoreSums[key] ?? 0) / (scoreCounts[key] ?? 1),
        ),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }

  /// Combines AniList's `User.statistics` with client-side fallbacks derived
  /// from [entries] whenever AniList omits or returns empty breakdowns
  /// (common for manga `statuses`/`formats` and newly-added entries).
  ///
  /// AniList works its statistics out only now and then: after an import they
  /// may miss nearly the whole list for a day or more. Then [entries] tell
  /// more, and only what they can't (studios, lengths) stays as it was.
  static MediaStatsSummary resolveStats({
    required MediaStatsSummary apiStats,
    required List<MediaListEntry> entries,
    required String scoreFormat,
    required MediaType mediaType,
  }) {
    if (entries.isEmpty) return apiStats;

    // AniList leaves planned titles out of its numbers too.
    final started = [
      for (final entry in entries)
        if (entry.status != MediaListStatus.planning) entry,
    ];
    if (_isBehind(apiStats, started)) {
      final own = resolveStats(
        apiStats: const MediaStatsSummary(),
        entries: started,
        scoreFormat: scoreFormat,
        mediaType: mediaType,
      );
      return MediaStatsSummary(
        count: own.count,
        meanScore: own.meanScore,
        // AniList's also count what was seen again.
        minutesWatched: math.max(own.minutesWatched, apiStats.minutesWatched),
        episodesWatched: math.max(
          own.episodesWatched,
          apiStats.episodesWatched,
        ),
        chaptersRead: math.max(own.chaptersRead, apiStats.chaptersRead),
        volumesRead: math.max(own.volumesRead, apiStats.volumesRead),
        genres: own.genres,
        scores: own.scores,
        formats: own.formats,
        statuses: _deriveStatusStats(
          entries,
          scoreFormat,
          mediaType == MediaType.anime,
        ),
        studios: apiStats.studios,
        lengths: apiStats.lengths,
        releaseYears: own.releaseYears,
      );
    }

    final isAnime = mediaType == MediaType.anime;
    int entryEffortMinutes(MediaListEntry e) =>
        isAnime ? e.progress * (e.media.duration ?? 24) : 0;

    final count = apiStats.count > 0 ? apiStats.count : entries.length;

    var totalMinutes = 0;
    var totalUnits = 0;
    var totalVolumes = 0;
    var scoredSum = 0.0;
    var scoredCount = 0;

    for (final e in entries) {
      totalMinutes += entryEffortMinutes(e);
      totalUnits += e.progress;
      totalVolumes += e.progressVolumes;
      if (e.score > 0) {
        final s100 = DuoComparison.normalizeScore(e.score, scoreFormat);
        if (s100 > 0) {
          scoredSum += s100;
          scoredCount++;
        }
      }
    }

    final minutesWatched = isAnime
        ? (apiStats.minutesWatched > 0 ? apiStats.minutesWatched : totalMinutes)
        : apiStats.minutesWatched;
    final episodesWatched = isAnime
        ? (apiStats.episodesWatched > 0 ? apiStats.episodesWatched : totalUnits)
        : apiStats.episodesWatched;
    final chaptersRead = !isAnime
        ? (apiStats.chaptersRead > 0 ? apiStats.chaptersRead : totalUnits)
        : apiStats.chaptersRead;
    final volumesRead = !isAnime
        ? (apiStats.volumesRead > 0 ? apiStats.volumesRead : totalVolumes)
        : apiStats.volumesRead;
    final meanScore = apiStats.meanScore > 0
        ? apiStats.meanScore
        : (scoredCount > 0 ? scoredSum / scoredCount : 0.0);

    final statuses = apiStats.statuses.isNotEmpty
        ? apiStats.statuses
        : _deriveStatusStats(entries, scoreFormat, isAnime);

    final formats = apiStats.formats.isNotEmpty
        ? apiStats.formats
        : _deriveFormatStats(entries, scoreFormat, mediaType);

    final genres = apiStats.genres.isNotEmpty
        ? apiStats.genres
        : _deriveGenreStats(entries, scoreFormat, isAnime);

    final scores = apiStats.scores.isNotEmpty
        ? apiStats.scores
        : _deriveScoreStats(entries, scoreFormat, isAnime);

    final releaseYears = apiStats.releaseYears.isNotEmpty
        ? apiStats.releaseYears
        : _deriveReleaseYearStats(entries, scoreFormat, isAnime);

    return MediaStatsSummary(
      count: count,
      meanScore: meanScore,
      minutesWatched: minutesWatched,
      episodesWatched: episodesWatched,
      chaptersRead: chaptersRead,
      volumesRead: volumesRead,
      genres: genres,
      scores: scores,
      formats: formats,
      statuses: statuses,
      studios: apiStats.studios,
      lengths: apiStats.lengths,
      releaseYears: releaseYears,
    );
  }

  /// Whether [apiStats] miss more than a tenth of the list. A few titles added
  /// since don't count: AniList's own breakdowns are fuller than ours.
  static bool _isBehind(
    MediaStatsSummary apiStats,
    List<MediaListEntry> started,
  ) => apiStats.count > 0 && started.length * 10 > apiStats.count * 11;

  static List<StatusStat> _deriveStatusStats(
    List<MediaListEntry> entries,
    String scoreFormat,
    bool isAnime,
  ) {
    final acc = _groupEntries(
      entries,
      scoreFormat,
      isAnime,
      keysFor: (e) => [e.status.apiValue],
    );
    return [
      for (final g in acc.values)
        StatusStat(
          status: g.key,
          count: g.count,
          meanScore: g.meanScore,
          minutesWatched: g.minutesWatched,
          chaptersRead: g.chaptersRead,
        ),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }

  static List<FormatStat> _deriveFormatStats(
    List<MediaListEntry> entries,
    String scoreFormat,
    MediaType mediaType,
  ) {
    final fallbackFormat = mediaType == MediaType.manga ? 'MANGA' : 'TV';
    final acc = _groupEntries(
      entries,
      scoreFormat,
      mediaType == MediaType.anime,
      keysFor: (e) {
        final raw = e.media.format?.trim();
        return [(raw != null && raw.isNotEmpty) ? raw : fallbackFormat];
      },
    );
    return [
      for (final g in acc.values)
        FormatStat(
          format: g.key,
          count: g.count,
          meanScore: g.meanScore,
          minutesWatched: g.minutesWatched,
          chaptersRead: g.chaptersRead,
        ),
    ]..sort((a, b) => b.count.compareTo(a.count));
  }

  static List<GenreStat> _deriveGenreStats(
    List<MediaListEntry> entries,
    String scoreFormat,
    bool isAnime,
  ) {
    final acc = _groupEntries(
      entries,
      scoreFormat,
      isAnime,
      keysFor: (e) => e.media.genres,
    );
    final list = [
      for (final g in acc.values)
        GenreStat(
          genre: g.key,
          count: g.count,
          meanScore: g.meanScore,
          minutesWatched: g.minutesWatched,
          chaptersRead: g.chaptersRead,
        ),
    ]..sort((a, b) => b.count.compareTo(a.count));
    return list.take(10).toList();
  }

  static List<ScoreStat> _deriveScoreStats(
    List<MediaListEntry> entries,
    String scoreFormat,
    bool isAnime,
  ) {
    final counts = <int, int>{};
    final mins = <int, int>{};
    final chaps = <int, int>{};
    for (final e in entries) {
      if (e.score <= 0) continue;
      final s100 = DuoComparison.normalizeScore(e.score, scoreFormat);
      if (s100 <= 0) continue;
      final key = scoreToBucket(s100) * 10;
      counts[key] = (counts[key] ?? 0) + 1;
      if (isAnime) {
        mins[key] = (mins[key] ?? 0) + e.progress * (e.media.duration ?? 24);
      } else {
        chaps[key] = (chaps[key] ?? 0) + e.progress;
      }
    }
    return [
      for (final key in counts.keys)
        ScoreStat(
          score: key,
          count: counts[key]!,
          minutesWatched: mins[key] ?? 0,
          chaptersRead: chaps[key] ?? 0,
        ),
    ]..sort((a, b) => a.score.compareTo(b.score));
  }

  static List<ReleaseYearStat> _deriveReleaseYearStats(
    List<MediaListEntry> entries,
    String scoreFormat,
    bool isAnime,
  ) {
    final acc = _groupEntries(
      entries,
      scoreFormat,
      isAnime,
      keysFor: (e) {
        final yr = e.media.releaseYear;
        return (yr != null && yr > 0) ? ['$yr'] : const [];
      },
    );
    return [
      for (final g in acc.values)
        ReleaseYearStat(
          releaseYear: int.parse(g.key),
          count: g.count,
          meanScore: g.meanScore,
          minutesWatched: g.minutesWatched,
          chaptersRead: g.chaptersRead,
        ),
    ]..sort((a, b) => a.releaseYear.compareTo(b.releaseYear));
  }

  static Map<String, _StatsGroupAcc> _groupEntries(
    List<MediaListEntry> entries,
    String scoreFormat,
    bool isAnime, {
    required Iterable<String> Function(MediaListEntry entry) keysFor,
  }) {
    final map = <String, _StatsGroupAcc>{};
    for (final e in entries) {
      final keys = keysFor(e);
      if (keys.isEmpty) continue;
      final s100 = e.score > 0
          ? DuoComparison.normalizeScore(e.score, scoreFormat)
          : 0.0;
      final mins = isAnime ? e.progress * (e.media.duration ?? 24) : 0;
      final chaps = isAnime ? 0 : e.progress;
      for (final key in keys) {
        final acc = map.putIfAbsent(key, () => _StatsGroupAcc(key));
        acc.count++;
        acc.minutesWatched += mins;
        acc.chaptersRead += chaps;
        if (s100 > 0) {
          acc.scoreSum += s100;
          acc.scoreCount++;
        }
      }
    }
    return map;
  }
}

class _StatsGroupAcc {
  _StatsGroupAcc(this.key);
  final String key;
  int count = 0;
  int minutesWatched = 0;
  int chaptersRead = 0;
  double scoreSum = 0;
  int scoreCount = 0;

  double get meanScore => scoreCount > 0 ? scoreSum / scoreCount : 0;
}
