import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

class MalFuzzyDate {
  const MalFuzzyDate({this.year, this.month, this.day});

  final int? year;
  final int? month;
  final int? day;

  bool get isValid => year != null && year! > 0;

  Map<String, int> toAniListInput() {
    final map = <String, int>{};
    final y = year;
    if (y != null && y > 0) {
      map['year'] = y;
    }
    final m = month;
    if (m != null && m > 0) {
      map['month'] = m;
    }
    final d = day;
    if (d != null && d > 0) {
      map['day'] = d;
    }
    return map;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is MalFuzzyDate &&
            other.year == year &&
            other.month == month &&
            other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);
}

class MalListEntry {
  const MalListEntry({
    required this.malId,
    required this.type,
    required this.title,
    required this.status,
    required this.progress,
    this.progressVolumes,
    required this.score,
    this.repeat = 0,
    this.notes,
    this.startedAt,
    this.completedAt,
    this.fallbackStartedAt,
    this.fallbackCompletedAt,
  });

  final int malId;
  final MediaType type;
  final String title;
  final MediaListStatus status;
  final int progress;
  final int? progressVolumes;
  final int score;
  final int repeat;
  final String? notes;
  final MalFuzzyDate? startedAt;
  final MalFuzzyDate? completedAt;
  final MalFuzzyDate? fallbackStartedAt;
  final MalFuzzyDate? fallbackCompletedAt;

  MalFuzzyDate? effectiveStartedAt(bool useFallback) {
    if (startedAt != null && startedAt!.isValid) return startedAt;
    if (useFallback &&
        fallbackStartedAt != null &&
        fallbackStartedAt!.isValid) {
      return fallbackStartedAt;
    }
    return null;
  }

  MalFuzzyDate? effectiveCompletedAt(bool useFallback) {
    if (completedAt != null && completedAt!.isValid) return completedAt;
    if (useFallback &&
        fallbackCompletedAt != null &&
        fallbackCompletedAt!.isValid) {
      return fallbackCompletedAt;
    }
    return null;
  }
}

class MalXmlParseResult {
  const MalXmlParseResult({
    required this.animeEntries,
    required this.mangaEntries,
    this.sourceUsername,
  });

  final List<MalListEntry> animeEntries;
  final List<MalListEntry> mangaEntries;
  final String? sourceUsername;

  List<MalListEntry> get allEntries => [...animeEntries, ...mangaEntries];

  int get totalCount => animeEntries.length + mangaEntries.length;
}

enum MalFavoriteCategory { anime, manga, character, staff, studio }

class MalFavoriteItem {
  const MalFavoriteItem({
    required this.category,
    required this.malId,
    required this.name,
    this.subtitle,
    this.imageUrl,
    this.aniListId,
    this.aniListName,
    this.aniListImageUrl,
    this.alreadyFavorited = false,
    this.selected = false,
  });

  final MalFavoriteCategory category;
  final int malId;
  final String name;
  final String? subtitle;
  final String? imageUrl;
  final int? aniListId;
  final String? aniListName;
  final String? aniListImageUrl;
  final bool alreadyFavorited;
  final bool selected;

  bool get isMatched => aniListId != null && aniListId! > 0;

  bool get isToImport => selected && isMatched && !alreadyFavorited;

  MalFavoriteItem copyWith({
    MalFavoriteCategory? category,
    int? malId,
    String? name,
    String? subtitle,
    String? imageUrl,
    int? aniListId,
    String? aniListName,
    String? aniListImageUrl,
    bool? alreadyFavorited,
    bool? selected,
  }) {
    return MalFavoriteItem(
      category: category ?? this.category,
      malId: malId ?? this.malId,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      imageUrl: imageUrl ?? this.imageUrl,
      aniListId: aniListId ?? this.aniListId,
      aniListName: aniListName ?? this.aniListName,
      aniListImageUrl: aniListImageUrl ?? this.aniListImageUrl,
      alreadyFavorited: alreadyFavorited ?? this.alreadyFavorited,
      selected: selected ?? this.selected,
    );
  }
}

class MalProfilePreview {
  const MalProfilePreview({
    required this.username,
    required this.animeEntries,
    required this.mangaEntries,
    required this.favorites,
    this.animeUnavailable = false,
    this.mangaUnavailable = false,
    this.favoritesError,
  });

  final String username;
  final List<MalListEntry> animeEntries;
  final List<MalListEntry> mangaEntries;
  final List<MalFavoriteItem> favorites;
  final bool animeUnavailable;
  final bool mangaUnavailable;
  final Object? favoritesError;

  MalProfilePreview withFavorites(List<MalFavoriteItem> favorites) =>
      MalProfilePreview(
        username: username,
        animeEntries: animeEntries,
        mangaEntries: mangaEntries,
        favorites: favorites,
        animeUnavailable: animeUnavailable,
        mangaUnavailable: mangaUnavailable,
        favoritesError: favoritesError,
      );
}

/// What a MAL preview/import is doing right now; views turn it into text.
enum MalImportStepKind {
  queryingMal,
  fetchingList,
  fetchingListCount,
  fetchingFavorites,
  matchingFavorites,
  starting,
  checkingList,
  waitingRateLimit,
  mappingIds,
  importingList,
  importingListCount,
  importingFavoritesCount,
}

class MalImportStep {
  const MalImportStep(
    this.kind, {
    this.mediaType,
    this.username,
    this.count,
    this.total,
  });

  final MalImportStepKind kind;
  final MediaType? mediaType;
  final String? username;

  /// Items done so far, IDs being mapped, or seconds left for a rate limit.
  final int? count;
  final int? total;
}

class MalImportProgress {
  const MalImportProgress({
    required this.phase,
    required this.processed,
    required this.total,
    required this.imported,
    required this.skipped,
    required this.notFound,
    required this.failed,
  });

  final MalImportStep phase;
  final int processed;
  final int total;
  final int imported;
  final int skipped;
  final int notFound;
  final int failed;

  double get fraction => total > 0 ? (processed / total).clamp(0.0, 1.0) : 0.0;
}

class MalImportSummary {
  const MalImportSummary({
    required this.importedListEntries,
    required this.importedFavorites,
    required this.skipped,
    required this.notFoundTitles,
    required this.failedTitles,
    required this.sentFavorites,
    this.cancelled = false,
    this.error,
  });

  final int importedListEntries;
  final int importedFavorites;
  final int skipped;
  final List<String> notFoundTitles;
  final List<String> failedTitles;

  /// The favourites AniList may have taken, even when its answer got lost:
  /// all that were sent, save those it refused.
  final Set<MalFavoriteItem> sentFavorites;
  final bool cancelled;
  final Object? error;

  int get totalImported => importedListEntries + importedFavorites;
}
