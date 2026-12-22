import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/profile_stats_analytics.dart';

/// Share (0–1) of each person's scores that fall on [score] (10 to 1).
typedef DuoScoreShare = ({int score, double mine, double friend});

/// A title both have and what each gave it, on the 0–10 scale.
typedef DuoScoredTitle = ({Media media, double mine, double friend});

/// What the Compare stats tab shows, derived from a [DuoComparison].
class DuoStats {
  const DuoStats({
    required this.mine,
    required this.friend,
    required this.scores,
    required this.disagreements,
  });

  factory DuoStats.of(DuoComparison comparison, MediaType type) {
    final me = comparison.me;
    final friend = comparison.friend;
    final myEntries = [
      for (final item in comparison.shared) item.myEntry,
      ...comparison.onlyMe,
    ];
    final friendEntries = [
      for (final item in comparison.shared) item.friendEntry,
      ...comparison.onlyFriend,
    ];
    final myStats = _statsOf(me, myEntries, type);
    final friendStats = _statsOf(friend, friendEntries, type);
    return DuoStats(
      mine: myStats,
      friend: friendStats,
      scores: _scoreShares(
        _buckets(me, myStats, myEntries),
        _buckets(friend, friendStats, friendEntries),
      ),
      disagreements: _disagreements(comparison),
    );
  }

  final MediaStatsSummary mine;
  final MediaStatsSummary friend;

  /// From 10 to 1; empty when one of them never scored anything.
  final List<DuoScoreShare> scores;

  /// The titles whose scores are furthest apart (at least a point), widest
  /// gap first.
  final List<DuoScoredTitle> disagreements;

  static const int _maxDisagreements = 3;

  static MediaStatsSummary _statsOf(
    UserProfile profile,
    List<MediaListEntry> entries,
    MediaType type,
  ) => ProfileStatsAnalytics.resolveStats(
    apiStats: type == MediaType.anime ? profile.animeStats : profile.mangaStats,
    entries: entries,
    scoreFormat: profile.scoreFormat,
    mediaType: type,
  );

  static List<ScoreBucketBreakdown> _buckets(
    UserProfile profile,
    MediaStatsSummary stats,
    List<MediaListEntry> entries,
  ) => ProfileStatsAnalytics.buildScoreBuckets(
    apiScores: stats.scores,
    entries: entries,
    scoreFormat: profile.scoreFormat,
  );

  static List<DuoScoreShare> _scoreShares(
    List<ScoreBucketBreakdown> mine,
    List<ScoreBucketBreakdown> friend,
  ) {
    final myTotal = mine.fold<int>(0, (sum, b) => sum + b.totalCount);
    final friendTotal = friend.fold<int>(0, (sum, b) => sum + b.totalCount);
    if (myTotal == 0 || friendTotal == 0) return const [];
    return [
      for (var i = 0; i < mine.length; i++)
        (
          score: mine[i].bucket,
          mine: mine[i].totalCount / myTotal,
          friend: friend[i].totalCount / friendTotal,
        ),
    ];
  }

  static List<DuoScoredTitle> _disagreements(DuoComparison comparison) {
    double gapOf(DuoScoredTitle d) => (d.mine - d.friend).abs();
    final apart = <DuoScoredTitle>[
      for (final item in comparison.shared)
        if (item.bothScored)
          (
            media: item.media,
            mine: comparison.scoresOf(item).mine,
            friend: comparison.scoresOf(item).friend,
          ),
    ]..removeWhere((d) => gapOf(d) < 1);
    apart.sort((a, b) => gapOf(b).compareTo(gapOf(a)));
    return apart.take(_maxDisagreements).toList();
  }
}
