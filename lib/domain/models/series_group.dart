import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/season_number.dart';

/// Which titles follow which (sequels and prequels only) around a user's
/// list, and what else tells the same story.
class SeriesLinks {
  const SeriesLinks({
    required this.pairs,
    required this.asked,
    this.linked = const {},
    this.related = const {},
  });

  /// The relations [related] holds. Summaries, adverts and crossovers don't
  /// count: they link Dragon Ball to One Piece.
  static const extras = {'SIDE_STORY', 'SPIN_OFF', 'ALTERNATIVE'};

  /// Two titles of the same series, by media id.
  final List<(int, int)> pairs;

  /// The titles of the list whose links are known, even when they have none.
  final Set<int> asked;

  /// The titles at the other end of a link, on the list or not.
  final Map<int, Media> linked;

  /// The [extras] of each title of the list.
  final Map<int, List<MediaRelation>> related;
}

/// One title of a series, on the user's list ([entry]) or not.
class SeriesPart {
  const SeriesPart({
    required this.media,
    this.entry,
    this.number,
    this.relation,
  });

  final Media media;
  final MediaListEntry? entry;

  /// Null when its title doesn't say which season it is.
  final SeasonNumber? number;

  /// How it relates to the series; null for the series itself.
  final MediaRelation? relation;

  bool get isCompleted => entry?.status == MediaListStatus.completed;
}

/// The titles of one series in the order they came out, with at least two
/// completed ones.
class SeriesGroup {
  SeriesGroup(this.parts, {this.extras = const []})
    : completed = [
        for (final part in parts)
          if (part.isCompleted) part,
      ];

  final List<SeriesPart> parts;

  /// Side stories, spin-offs and other versions, in the order they came out.
  /// Never part of what the card counts.
  final List<SeriesPart> extras;

  /// What the series' card stands for.
  final List<SeriesPart> completed;

  /// The same for as long as the first title is on the list.
  int get id => completed.first.media.id;

  MediaTitle get title => _base.title;

  Media get _base =>
      (parts.where((p) => p.media.isSeries).firstOrNull ?? parts.first).media;

  /// How many seasons were completed, or null when some completed title
  /// isn't a numbered season (a film, an arc with its own name).
  int? get seasonCount => _seasonsIn(completed);

  /// How much of what is out was completed, in seasons or, when that can't
  /// tell, in titles; null once there is nothing left.
  ({int count, int total, bool inSeasons})? get unfinished {
    final out = [
      for (final part in parts)
        if (part.isCompleted || part.media.isReleased) part,
    ];
    if (out.length == completed.length) return null;
    final count = seasonCount, total = _seasonsIn(out);
    return count != null && total != null && total > count
        ? (count: count, total: total, inSeasons: true)
        : (count: completed.length, total: out.length, inSeasons: false);
  }

  static int? _seasonsIn(List<SeriesPart> parts) {
    final seasons = <int>{};
    for (final part in parts) {
      final number = part.number;
      if (number == null) return null;
      seasons.add(number.season);
    }
    return seasons.length;
  }

  int get episodes => completed.fold(
    0,
    (sum, part) => sum + (part.media.episodes ?? part.entry!.progress),
  );

  /// The mean of the scores given, in the user's own system; 0 with none.
  double get score {
    final scores = [
      for (final part in completed)
        if (part.entry!.score > 0) part.entry!.score,
    ];
    return scores.isEmpty ? 0 : scores.reduce((a, b) => a + b) / scores.length;
  }

  /// The one scored above every other; null in a tie or with a single score.
  SeriesPart? get favorite {
    final scored = [
      for (final part in completed)
        if (part.entry!.score > 0) part,
    ]..sort((a, b) => b.entry!.score.compareTo(a.entry!.score));
    if (scored.length < 2 || scored[0].entry!.score == scored[1].entry!.score) {
      return null;
    }
    return scored.first;
  }

  /// The one finished last, to say when.
  MediaListEntry get lastFinished => completed
      .map((part) => part.entry!)
      .reduce((a, b) => _day(b) > _day(a) ? b : a);

  /// The series as a single title of the list, only for putting it in order:
  /// the name and mean its card shows, the mean of AniList's scores, the last
  /// season finished and the last change made to any of them.
  MediaListEntry get asEntry {
    final entries = [for (final part in completed) part.entry!];
    final averages = [for (final entry in entries) ?entry.media.averageScore];
    return MediaListEntry(
      id: entries.first.id,
      mediaId: id,
      status: MediaListStatus.completed,
      score: score,
      progress: episodes,
      completedAt: lastFinished.completedAt,
      updatedAt: entries.map((e) => e.updatedAt).reduce(math.max),
      media: Media(
        id: id,
        type: entries.first.media.type,
        title: title,
        averageScore: averages.isEmpty
            ? null
            : (averages.reduce((a, b) => a + b) / averages.length).round(),
      ),
    );
  }

  static int _day(MediaListEntry entry) {
    final date = entry.completedAt;
    return (date.year ?? 0) * 10000 + (date.month ?? 0) * 100 + (date.day ?? 0);
  }
}

extension on Media {
  /// Told in episodes, unlike a film or a special.
  bool get isSeries => const {'TV', 'TV_SHORT', 'ONA'}.contains(format);
}
