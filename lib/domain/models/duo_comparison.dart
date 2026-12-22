import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';

class DuoAffinityBreakdown {
  const DuoAffinityBreakdown({
    required this.tastePercent,
    required this.relativeAlignmentPercent,
    required this.directAgreementPercent,
    required this.genreSimilarityPercent,
    required this.hasGenreSignal,
    required this.catalogOverlapPercent,
    required this.engagementPercent,
    required this.sharedFavCount,
    required this.statusClashCount,
    required this.scoredCount,
    required this.sharedActiveCount,
  });

  final int tastePercent;
  final int relativeAlignmentPercent;
  final int directAgreementPercent;
  final int genreSimilarityPercent;
  final bool hasGenreSignal;
  final int catalogOverlapPercent;
  final int engagementPercent;
  final int sharedFavCount;
  final int statusClashCount;
  final int scoredCount;
  final int sharedActiveCount;
}

class DuoSharedItem {
  const DuoSharedItem({
    required this.media,
    required this.myEntry,
    required this.friendEntry,
  });

  final Media media;
  final MediaListEntry myEntry;
  final MediaListEntry friendEntry;

  bool get bothScored => myEntry.score > 0 && friendEntry.score > 0;

  bool get bothWatching =>
      (myEntry.status == MediaListStatus.current ||
          myEntry.status == MediaListStatus.repeating) &&
      (friendEntry.status == MediaListStatus.current ||
          friendEntry.status == MediaListStatus.repeating);

  bool get bothCompleted =>
      myEntry.status == MediaListStatus.completed &&
      friendEntry.status == MediaListStatus.completed;

  double normalizedScoreDifference(String myFormat, String friendFormat) {
    if (!bothScored) return 0;
    final myNorm = DuoComparison.normalizeScore(myEntry.score, myFormat);
    final friendNorm = DuoComparison.normalizeScore(
      friendEntry.score,
      friendFormat,
    );
    return (myNorm - friendNorm).abs();
  }
}

/// How present a genre is in each list, as a share (0–1) of its titles.
class DuoGenreShare {
  const DuoGenreShare({
    required this.genre,
    required this.mine,
    required this.friend,
  });

  final String genre;
  final double mine;
  final double friend;
}

class DuoComparison {
  const DuoComparison({
    required this.me,
    required this.friend,
    required this.shared,
    required this.onlyMe,
    required this.onlyFriend,
    required this.compatibilityPercent,
    this.commonGenres = const [],
    this.affinityBreakdown,
    this.genreShares = const [],
  });

  final UserProfile me;
  final UserProfile friend;
  final List<DuoSharedItem> shared;
  final List<MediaListEntry> onlyMe;
  final List<MediaListEntry> onlyFriend;
  final int compatibilityPercent;
  final List<String> commonGenres;
  final DuoAffinityBreakdown? affinityBreakdown;

  /// The genres most present in the two lists together, planned titles aside;
  /// empty when one of the lists is too small to tell.
  final List<DuoGenreShare> genreShares;

  int get sharedWatchingCount => shared.where((s) => s.bothWatching).length;

  int get bothScoredCount => shared.where((s) => s.bothScored).length;

  /// Percentage agreement (0..100) across shared titles scored by both users.
  int? get scoreAgreementPercent {
    var count = 0;
    var diffSum = 0.0;
    for (final item in shared) {
      if (!item.bothScored) continue;
      final myNorm = normalizeScore(item.myEntry.score, me.scoreFormat);
      final friendNorm = normalizeScore(
        item.friendEntry.score,
        friend.scoreFormat,
      );
      diffSum += (myNorm - friendNorm).abs() / 100.0;
      count++;
    }
    if (count == 0) return null;
    return ((1.0 - (diffSum / count)) * 100).round().clamp(0, 100);
  }

  /// Mean normalized scores (0..10 scale) across shared titles scored by both.
  ({double myMean, double friendMean})? get sharedMeanScoresPer10 {
    var count = 0;
    var mySum = 0.0;
    var friendSum = 0.0;
    for (final item in shared) {
      if (!item.bothScored) continue;
      mySum += normalizeScore(item.myEntry.score, me.scoreFormat) / 10.0;
      friendSum +=
          normalizeScore(item.friendEntry.score, friend.scoreFormat) / 10.0;
      count++;
    }
    if (count == 0) return null;
    return (myMean: mySum / count, friendMean: friendSum / count);
  }

  /// What each gave a title, on the 0–10 scale (0: not scored).
  ({double mine, double friend}) scoresOf(DuoSharedItem item) => (
    mine: normalizeScore(item.myEntry.score, me.scoreFormat) / 10,
    friend: normalizeScore(item.friendEntry.score, friend.scoreFormat) / 10,
  );

  static double normalizeScore(double score, String scoreFormat) {
    if (score <= 0) return 0;
    switch (scoreFormat) {
      case 'POINT_100':
        return score.clamp(0.0, 100.0);
      case 'POINT_10_DECIMAL':
      case 'POINT_10':
        return (score * 10.0).clamp(0.0, 100.0);
      case 'POINT_5':
        return (score * 20.0).clamp(0.0, 100.0);
      case 'POINT_3':
        return ((score / 3.0) * 100.0).clamp(0.0, 100.0);
      default:
        return (score > 10 ? score : score * 10.0).clamp(0.0, 100.0);
    }
  }

  static DuoComparison compute({
    required UserProfile me,
    required UserProfile friend,
    required List<MediaListEntry> myEntries,
    required List<MediaListEntry> friendEntries,
    MediaType? mediaType,
  }) {
    final resolvedType =
        mediaType ??
        (myEntries.isNotEmpty
            ? myEntries.first.media.type
            : (friendEntries.isNotEmpty
                  ? friendEntries.first.media.type
                  : MediaType.anime));
    final myMap = {for (final e in myEntries) e.mediaId: e};
    final friendMap = {for (final e in friendEntries) e.mediaId: e};

    final shared = <DuoSharedItem>[];
    final onlyMe = <MediaListEntry>[];
    final onlyFriend = <MediaListEntry>[];
    final sharedGenreCounts = <String, int>{};

    for (final entry in myMap.values) {
      final fEntry = friendMap[entry.mediaId];
      if (fEntry != null) {
        shared.add(
          DuoSharedItem(
            media: entry.media,
            myEntry: entry,
            friendEntry: fEntry,
          ),
        );
        for (final g in entry.media.genres) {
          sharedGenreCounts[g] = (sharedGenreCounts[g] ?? 0) + 1;
        }
      } else {
        onlyMe.add(entry);
      }
    }

    for (final fEntry in friendMap.values) {
      if (!myMap.containsKey(fEntry.mediaId)) {
        onlyFriend.add(fEntry);
      }
    }

    shared.sort((a, b) {
      final aBoth = a.bothScored ? 1 : 0;
      final bBoth = b.bothScored ? 1 : 0;
      if (aBoth != bBoth) return bBoth.compareTo(aBoth);
      return b.myEntry.updatedAt.compareTo(a.myEntry.updatedAt);
    });

    onlyFriend.sort((a, b) => b.score.compareTo(a.score));
    onlyMe.sort((a, b) => b.score.compareTo(a.score));

    final commonGenres = sharedGenreCounts.keys.toList()
      ..sort(
        (a, b) =>
            (sharedGenreCounts[b] ?? 0).compareTo(sharedGenreCounts[a] ?? 0),
      );

    // Affinity: how alike the scores are (directly and around each one's mean),
    // the genres (cosine), the titles in common without the planned ones
    // (Ochiai) and what both finished or favourited, minus status clashes.
    final scoredItems = shared.where((s) => s.bothScored).toList();
    final scoredCount = scoredItems.length;

    var directAgreement = 0.0;
    var relativeAlignment = 0.0;
    var tasteAlignment = 0.0;

    if (scoredCount > 0) {
      final xs = <double>[];
      final ys = <double>[];
      var absDiffSum = 0.0;

      for (final item in scoredItems) {
        final x = normalizeScore(item.myEntry.score, me.scoreFormat) / 100.0;
        final y =
            normalizeScore(item.friendEntry.score, friend.scoreFormat) / 100.0;
        xs.add(x);
        ys.add(y);
        absDiffSum += (x - y).abs();
      }

      directAgreement = (1.0 - (absDiffSum / scoredCount)).clamp(0.0, 1.0);

      if (scoredCount == 1) {
        relativeAlignment = directAgreement;
        tasteAlignment = directAgreement;
      } else {
        final mx = xs.reduce((a, b) => a + b) / scoredCount;
        final my = ys.reduce((a, b) => a + b) / scoredCount;

        var centeredAbsDiffSum = 0.0;
        var num = 0.0;
        var denX = 0.0;
        var denY = 0.0;

        for (var i = 0; i < scoredCount; i++) {
          final dx = xs[i] - mx;
          final dy = ys[i] - my;
          centeredAbsDiffSum += (dx - dy).abs();
          num += dx * dy;
          denX += dx * dx;
          denY += dy * dy;
        }

        final centeredCloseness =
            (1.0 - (centeredAbsDiffSum / scoredCount) * 2.0).clamp(0.0, 1.0);

        if (scoredCount >= 3 && denX > 1e-4 && denY > 1e-4) {
          final r = (num / math.sqrt(denX * denY)).clamp(-1.0, 1.0);
          final pearsonUnit = ((r + 1.0) / 2.0).clamp(0.0, 1.0);
          relativeAlignment = (pearsonUnit * 0.50 + centeredCloseness * 0.50)
              .clamp(0.0, 1.0);
        } else {
          relativeAlignment = centeredCloseness;
        }

        tasteAlignment = (relativeAlignment * 0.60 + directAgreement * 0.40)
            .clamp(0.0, 1.0);
      }
    }

    // Signal 2: Genre cosine similarity (stats first, fallback to entries).
    final myGenreVec = _buildGenreVector(
      stats: resolvedType == MediaType.anime ? me.animeStats : me.mangaStats,
      entries: myEntries,
      scoreFormat: me.scoreFormat,
    );
    final friendGenreVec = _buildGenreVector(
      stats: resolvedType == MediaType.anime
          ? friend.animeStats
          : friend.mangaStats,
      entries: friendEntries,
      scoreFormat: friend.scoreFormat,
    );
    final genreSim = _cosineSimilarity(myGenreVec, friendGenreVec);
    final hasGenreSignal = genreSim != null;

    // Signal 3: Ochiai catalog overlap excluding Planning.
    final myActive = myMap.values
        .where((e) => e.status != MediaListStatus.planning)
        .length;
    final friendActive = friendMap.values
        .where((e) => e.status != MediaListStatus.planning)
        .length;
    final sharedActiveItems = shared
        .where(
          (s) =>
              s.myEntry.status != MediaListStatus.planning &&
              s.friendEntry.status != MediaListStatus.planning,
        )
        .toList();
    final sharedActiveCount = sharedActiveItems.length;

    final double catalogOverlap;
    if (myActive == 0 || friendActive == 0 || sharedActiveCount == 0) {
      catalogOverlap = 0.0;
    } else {
      final ochiai = (sharedActiveCount / math.sqrt(myActive * friendActive))
          .clamp(0.0, 1.0);
      catalogOverlap = math.pow(ochiai, 0.65).toDouble().clamp(0.0, 1.0);
    }

    // Signal 4: Engagement (both completed / watching) + shared favourites - clashes.
    final myFavs = resolvedType == MediaType.anime
        ? me.favouriteAnimeIds
        : me.favouriteMangaIds;
    final friendFavs = resolvedType == MediaType.anime
        ? friend.favouriteAnimeIds
        : friend.favouriteMangaIds;
    final sharedFavCount = myFavs.intersection(friendFavs).length;

    var positiveEngagementCount = 0;
    var statusClashCount = 0;
    for (final s in shared) {
      if (s.bothCompleted || s.bothWatching) {
        positiveEngagementCount++;
      }
      final myLiked =
          s.myEntry.status == MediaListStatus.completed &&
          normalizeScore(s.myEntry.score, me.scoreFormat) >= 80;
      final friendLiked =
          s.friendEntry.status == MediaListStatus.completed &&
          normalizeScore(s.friendEntry.score, friend.scoreFormat) >= 80;
      final myDropped = s.myEntry.status == MediaListStatus.dropped;
      final friendDropped = s.friendEntry.status == MediaListStatus.dropped;
      if ((myLiked && friendDropped) || (friendLiked && myDropped)) {
        statusClashCount++;
      }
    }

    final double engagementScore;
    if (sharedActiveCount == 0) {
      engagementScore = 0.0;
    } else {
      final completionRatio = (positiveEngagementCount / sharedActiveCount)
          .clamp(0.0, 1.0);
      engagementScore = (completionRatio + 0.15 * sharedFavCount).clamp(
        0.0,
        1.0,
      );
    }

    final confidence = (scoredCount / 8.0).clamp(0.0, 1.0);
    final genreScore = genreSim ?? 0.5;
    final effectiveTaste = scoredCount == 0
        ? (hasGenreSignal ? genreScore : 0.0)
        : (hasGenreSignal
              ? (tasteAlignment * confidence +
                    (0.35 + 0.55 * genreScore) * (1.0 - confidence))
              : tasteAlignment);

    final int rawCompat;
    if (shared.isEmpty) {
      rawCompat = 0;
    } else {
      var weightedSum = 0.0;
      var totalWeight = 0.0;

      if (scoredCount > 0 || hasGenreSignal) {
        weightedSum += effectiveTaste * 0.45;
        totalWeight += 0.45;
      }
      if (hasGenreSignal) {
        weightedSum += genreScore * 0.25;
        totalWeight += 0.25;
      }
      if (sharedActiveCount > 0) {
        weightedSum += catalogOverlap * 0.20;
        totalWeight += 0.20;
        weightedSum += engagementScore * 0.10;
        totalWeight += 0.10;
      }

      if (totalWeight == 0.0) {
        rawCompat = 0;
      } else {
        final clashPenalty = (statusClashCount * 0.03).clamp(0.0, 0.12);
        final combined = ((weightedSum / totalWeight) - clashPenalty).clamp(
          0.0,
          1.0,
        );
        rawCompat = (combined * 100).round().clamp(1, 100);
      }
    }

    final breakdown = DuoAffinityBreakdown(
      tastePercent: (effectiveTaste * 100).round().clamp(0, 100),
      relativeAlignmentPercent: (relativeAlignment * 100).round().clamp(0, 100),
      directAgreementPercent: (directAgreement * 100).round().clamp(0, 100),
      genreSimilarityPercent: hasGenreSignal
          ? (genreScore * 100).round().clamp(0, 100)
          : 0,
      hasGenreSignal: hasGenreSignal,
      catalogOverlapPercent: (catalogOverlap * 100).round().clamp(0, 100),
      engagementPercent: (engagementScore * 100).round().clamp(0, 100),
      sharedFavCount: sharedFavCount,
      statusClashCount: statusClashCount,
      scoredCount: scoredCount,
      sharedActiveCount: sharedActiveCount,
    );

    return DuoComparison(
      me: me,
      friend: friend,
      shared: shared,
      onlyMe: onlyMe,
      onlyFriend: onlyFriend,
      compatibilityPercent: rawCompat,
      commonGenres: commonGenres.take(3).toList(),
      affinityBreakdown: breakdown,
      genreShares: _computeGenreShares(myEntries, friendEntries),
    );
  }

  static List<DuoGenreShare> _computeGenreShares(
    List<MediaListEntry> myEntries,
    List<MediaListEntry> friendEntries,
  ) {
    Map<String, double> sharesOf(List<MediaListEntry> entries) {
      final active = entries
          .where((e) => e.status != MediaListStatus.planning)
          .toList();
      if (active.length < 5) return const {};
      final counts = <String, int>{};
      for (final entry in active) {
        for (final genre in entry.media.genres.toSet()) {
          if (genre.trim().isEmpty) continue;
          counts[genre] = (counts[genre] ?? 0) + 1;
        }
      }
      return counts.map((g, count) => MapEntry(g, count / active.length));
    }

    final mine = sharesOf(myEntries);
    final friend = sharesOf(friendEntries);
    if (mine.isEmpty || friend.isEmpty) return const [];
    final shares = [
      for (final genre in {...mine.keys, ...friend.keys})
        DuoGenreShare(
          genre: genre,
          mine: mine[genre] ?? 0,
          friend: friend[genre] ?? 0,
        ),
    ]..sort((a, b) => (b.mine + b.friend).compareTo(a.mine + a.friend));
    return shares.take(6).toList();
  }

  static Map<String, double> _buildGenreVector({
    required MediaStatsSummary stats,
    required List<MediaListEntry> entries,
    required String scoreFormat,
  }) {
    final vector = <String, double>{};
    if (stats.genres.isNotEmpty) {
      for (final g in stats.genres) {
        if (g.genre.trim().isEmpty || g.count <= 0) continue;
        final scoreWeight = 0.4 + 0.6 * (g.meanScore.clamp(0.0, 100.0) / 100.0);
        vector[g.genre] = math.log(1 + g.count) * scoreWeight;
      }
      if (vector.isNotEmpty) return vector;
    }

    final counts = <String, int>{};
    final scoreSums = <String, double>{};
    final scoreCounts = <String, int>{};
    for (final entry in entries) {
      if (entry.status == MediaListStatus.planning) continue;
      for (final g in entry.media.genres) {
        if (g.trim().isEmpty) continue;
        counts[g] = (counts[g] ?? 0) + 1;
        if (entry.score > 0) {
          scoreSums[g] =
              (scoreSums[g] ?? 0) + normalizeScore(entry.score, scoreFormat);
          scoreCounts[g] = (scoreCounts[g] ?? 0) + 1;
        }
      }
    }
    for (final entry in counts.entries) {
      final sc = scoreCounts[entry.key] ?? 0;
      final mean100 = sc > 0 ? (scoreSums[entry.key]! / sc) : 70.0;
      final scoreWeight = 0.4 + 0.6 * (mean100.clamp(0.0, 100.0) / 100.0);
      vector[entry.key] = math.log(1 + entry.value) * scoreWeight;
    }
    return vector;
  }

  static double? _cosineSimilarity(
    Map<String, double> a,
    Map<String, double> b,
  ) {
    if (a.isEmpty || b.isEmpty) return null;
    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    for (final v in a.values) {
      normA += v * v;
    }
    for (final v in b.values) {
      normB += v * v;
    }
    if (normA <= 0 || normB <= 0) return null;
    for (final entry in a.entries) {
      final bv = b[entry.key];
      if (bv != null) dot += entry.value * bv;
    }
    return (dot / (math.sqrt(normA) * math.sqrt(normB))).clamp(0.0, 1.0);
  }
}
