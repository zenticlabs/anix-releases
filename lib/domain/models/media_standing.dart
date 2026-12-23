import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// A theme or trope of a title ("Time Skip"), voted by AniList's users.
class MediaTag {
  const MediaTag({
    required this.name,
    required this.rank,
    this.isSpoiler = false,
  });

  final String name;

  /// How well it fits the title, in percent.
  final int rank;

  /// Whether knowing it spoils the story.
  final bool isSpoiler;

  /// A tag that fits a title less than this doesn't count when filtering by
  /// tags: what AniList's own search does unless told otherwise.
  static const int minRankToFilter = 18;

  static List<MediaTag> listFromJson(Iterable<Map<String, dynamic>> tags) => [
    for (final tag in tags)
      if (tag.text('name').isNotEmpty)
        MediaTag(
          name: tag.text('name'),
          rank: tag.integer('rank'),
          isSpoiler: tag.flag('isMediaSpoiler') || tag.flag('isGeneralSpoiler'),
        ),
  ]..sort((a, b) => b.rank.compareTo(a.rank));
}

/// The span a [MediaRanking] compares: of all time (nothing set), a year, or
/// a season of it.
typedef RankingPeriod = ({MediaSeason? season, int? year});

/// The place of a title among the others of its format.
class MediaRanking {
  const MediaRanking({
    required this.rank,
    required this.byScore,
    required this.period,
  });

  final int rank;

  /// By average score; otherwise by how many lists it is on.
  final bool byScore;
  final RankingPeriod period;

  static MediaRanking? tryParse(Map<String, dynamic> json) {
    final rank = json.integer('rank');
    final allTime = json.flag('allTime');
    final year = json.integerOrNull('year');
    if (rank <= 0 || (!allTime && year == null)) return null;
    return MediaRanking(
      rank: rank,
      byScore: json.text('type') == 'RATED',
      period: allTime
          ? (season: null, year: null)
          : (
              season: MediaSeason.fromApi(json.textOrNull('season')),
              year: year,
            ),
    );
  }
}

/// How a title does among AniList's users: its places, its scores and the
/// lists it is on.
class MediaStanding {
  const MediaStanding({
    this.popularity = 0,
    this.favourites = 0,
    this.rankings = const [],
    this.scores = const [],
    this.statuses = const [],
  });

  /// Lists it is on, whatever the status.
  final int popularity;
  final int favourites;

  /// The widest period first.
  final List<MediaRanking> rankings;

  /// People per score (100, 90 … 10); empty when nobody scored it.
  final List<({int score, int count})> scores;

  /// People per list status (AniList's code), those with someone.
  final List<({String status, int count})> statuses;

  bool get isEmpty =>
      popularity == 0 &&
      favourites == 0 &&
      rankings.isEmpty &&
      scores.isEmpty &&
      statuses.isEmpty;

  /// The place over the widest period AniList gives.
  MediaRanking? best({required bool byScore}) =>
      rankings.where((r) => r.byScore == byScore).firstOrNull;

  static const List<String> _statusOrder = [
    'COMPLETED',
    'CURRENT',
    'REPEATING',
    'PLANNING',
    'PAUSED',
    'DROPPED',
  ];

  static int _width(RankingPeriod period) => period.year == null
      ? 0
      : period.season == null
      ? 1
      : 2;

  factory MediaStanding.fromJson(Map<String, dynamic> json) {
    final stats = json.object('stats');
    final perScore = {
      for (final item in stats.objects('scoreDistribution'))
        item.integer('score'): item.integer('amount'),
    };
    final perStatus = {
      for (final item in stats.objects('statusDistribution'))
        item.text('status'): item.integer('amount'),
    };
    return MediaStanding(
      popularity: json.integer('popularity'),
      favourites: json.integer('favourites'),
      rankings: [
        for (final r in json.objects('rankings')) ?MediaRanking.tryParse(r),
      ]..sort((a, b) => _width(a.period).compareTo(_width(b.period))),
      scores: perScore.values.any((count) => count > 0)
          ? [
              for (var score = 100; score >= 10; score -= 10)
                (score: score, count: perScore[score] ?? 0),
            ]
          : const [],
      statuses: [
        for (final status in _statusOrder)
          if (perStatus[status] case final count? when count > 0)
            (status: status, count: count),
      ],
    );
  }
}
