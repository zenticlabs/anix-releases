import 'package:anix/core/config/app_language.dart';
import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/core/theme/app_score_style.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/list_milestones.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

// Display text for domain values. The domain layer keeps AniList codes and
// enums only; views call these with `context.l10n`, e.g.
// `media.formatLabel(context.l10n)` or `status.labelFor(l10n, type)`.

extension MediaTypeLabel on MediaType {
  String label(AppLocalizations l10n) => switch (this) {
    MediaType.anime => l10n.mediaTypeAnime,
    MediaType.manga => l10n.mediaTypeManga,
  };

  /// Short progress unit: "ep" / "cap".
  String unitLabel(AppLocalizations l10n) => switch (this) {
    MediaType.anime => l10n.unitEpisodeShort,
    MediaType.manga => l10n.unitChapterShort,
  };
}

extension MediaSeasonLabel on MediaSeason {
  String label(AppLocalizations l10n) => switch (this) {
    MediaSeason.winter => l10n.seasonWinter,
    MediaSeason.spring => l10n.seasonSpring,
    MediaSeason.summer => l10n.seasonSummer,
    MediaSeason.fall => l10n.seasonFall,
  };
}

extension MediaListStatusLabel on MediaListStatus {
  String labelFor(AppLocalizations l10n, MediaType type) {
    final isAnime = type == MediaType.anime;
    return switch (this) {
      MediaListStatus.current =>
        isAnime ? l10n.listStatusWatching : l10n.listStatusReading,
      MediaListStatus.planning => l10n.listStatusPlanning,
      MediaListStatus.completed => l10n.listStatusCompleted,
      MediaListStatus.paused => l10n.listStatusPaused,
      MediaListStatus.dropped => l10n.listStatusDropped,
      MediaListStatus.repeating =>
        isAnime ? l10n.listStatusRewatching : l10n.listStatusRereading,
    };
  }
}

extension MediaLabels on Media {
  String formatLabel(AppLocalizations l10n) =>
      mediaFormatLabel(l10n, format, fallbackType: type);

  String statusLabel(AppLocalizations l10n) => mediaStatusLabel(l10n, status);

  /// The line under a poster: the format, then "Releasing" while it airs,
  /// else the year when [withYear].
  String posterLine(AppLocalizations l10n, {bool withYear = false}) => [
    formatLabel(l10n),
    if (isReleasing)
      l10n.releasing
    else if (premiereLabel(l10n) case final premiere?)
      premiere
    else if (withYear && releaseYear != null)
      '$releaseYear',
  ].join(' • ');

  /// "Premieres Jan 9" for a title not out yet whose start day is known.
  String? premiereLabel(AppLocalizations l10n) {
    final year = startYear, month = startMonth, day = startDay;
    if (isReleased || year == null || month == null || day == null) {
      return null;
    }
    // Short, to fit under a cover: "Jan 9", "9 jan.".
    final pattern = l10n.localeName.startsWith('en') ? 'MMM d' : 'd MMM';
    final date = DateFormat(
      pattern,
      l10n.localeName,
    ).format(DateTime(year, month, day));
    return l10n.premieresOn(date);
  }

  String unitLabel(AppLocalizations l10n) => type.unitLabel(l10n);

  /// Cleaned synopsis, or a placeholder when AniList has none.
  String synopsis(AppLocalizations l10n) =>
      cleanDescription.isEmpty ? l10n.noSynopsis : cleanDescription;
}

String mediaFormatLabel(
  AppLocalizations l10n,
  String? format, {
  MediaType fallbackType = MediaType.anime,
}) => switch (format) {
  'TV' => 'TV',
  'TV_SHORT' => l10n.formatTvShort,
  'MOVIE' => l10n.formatMovie,
  'SPECIAL' => l10n.formatSpecial,
  'OVA' => 'OVA',
  'ONA' => 'ONA',
  'MUSIC' => l10n.formatMusic,
  'MANGA' => l10n.mediaTypeManga,
  'NOVEL' => l10n.formatNovel,
  'ONE_SHOT' => l10n.formatOneShot,
  null => fallbackType.label(l10n),
  _ => format,
};

/// AniList `MediaSource` values.
String mediaSourceLabel(AppLocalizations l10n, String? source) =>
    switch (source) {
      'MANGA' => l10n.mediaTypeManga,
      'LIGHT_NOVEL' => l10n.formatNovel,
      'ORIGINAL' => l10n.sourceOriginal,
      'WEB_NOVEL' => l10n.sourceWebNovel,
      'VISUAL_NOVEL' => l10n.sourceVisualNovel,
      'VIDEO_GAME' || 'GAME' => l10n.sourceGame,
      'NOVEL' => l10n.sourceNovel,
      'COMIC' => l10n.sourceComic,
      'DOUJINSHI' => l10n.sourceDoujinshi,
      'ANIME' => l10n.mediaTypeAnime,
      'LIVE_ACTION' => l10n.sourceLiveAction,
      'MULTIMEDIA_PROJECT' => l10n.sourceMultimedia,
      'PICTURE_BOOK' => l10n.sourcePictureBook,
      // Buckets of ProfileStatsAnalytics.buildSourceRadar.
      'GAME_VN' => l10n.sourceGameVn,
      _ => l10n.otherPlural,
    };

String mediaStatusLabel(AppLocalizations l10n, String? status) =>
    switch (status) {
      'FINISHED' => l10n.mediaStatusFinished,
      'RELEASING' => l10n.mediaStatusReleasing,
      'NOT_YET_RELEASED' => l10n.mediaStatusNotYetReleased,
      'CANCELLED' => l10n.mediaStatusCancelled,
      'HIATUS' => l10n.mediaStatusHiatus,
      null => l10n.unknown,
      _ => status,
    };

extension MediaCharacterLabel on MediaCharacter {
  String roleLabel(AppLocalizations l10n) => switch (role) {
    'MAIN' => l10n.roleMain,
    'SUPPORTING' => l10n.roleSupporting,
    'BACKGROUND' => l10n.roleBackground,
    _ => role,
  };
}

extension MediaRelationLabel on MediaRelation {
  String relationLabel(AppLocalizations l10n) => switch (relationType) {
    'SEQUEL' => l10n.relationSequel,
    'PREQUEL' => l10n.relationPrequel,
    'ADAPTATION' => l10n.relationAdaptation,
    'SOURCE' => l10n.relationSource,
    'SIDE_STORY' => l10n.relationSideStory,
    'SPIN_OFF' => l10n.relationSpinOff,
    'ALTERNATIVE' => l10n.relationAlternative,
    'PARENT' => l10n.relationParent,
    'SUMMARY' => l10n.relationSummary,
    'CHARACTER' => l10n.relationCharacter,
    'COMPILATION' => l10n.relationCompilation,
    'CONTAINS' => l10n.relationContains,
    'OTHER' => l10n.relationOther,
    _ => relationType.replaceAll('_', ' '),
  };
}

extension AiringEpisodeLabel on AiringEpisode {
  /// Time left until it airs ("2d 5h"), or "out now" once it has aired.
  String countdownLabel(AppLocalizations l10n) =>
      formattedCountdown ?? l10n.airingNow;
}

extension ListSortOptionLabel on ListSortOption {
  String label(AppLocalizations l10n) => switch (this) {
    ListSortOption.updated => l10n.sortUpdated,
    ListSortOption.recommended => l10n.sortRecommended,
    ListSortOption.score => l10n.sortScore,
    ListSortOption.completion => l10n.sortCompletion,
    ListSortOption.remaining => l10n.sortRemaining,
    ListSortOption.communityScore => l10n.sortAniListScore,
    ListSortOption.title => l10n.sortTitle,
    ListSortOption.nextEpisode => l10n.sortNextEpisode,
    ListSortOption.length => l10n.sortLength,
    ListSortOption.added => l10n.sortAdded,
    ListSortOption.release => l10n.sortReleaseDate,
    ListSortOption.popularity => l10n.sortByPopularity,
  };

  /// Its name in the list, short enough to share a line with the
  /// words of both ends.
  String shortLabel(AppLocalizations l10n) => switch (this) {
    ListSortOption.completion => l10n.sortFinishDate,
    ListSortOption.communityScore => l10n.sortAniListScoreShort,
    _ => label(l10n),
  };

  /// What comes first, in this order's own words.
  String firstLabel(
    AppLocalizations l10n, {
    required bool isAscending,
  }) => switch (this) {
    ListSortOption.updated ||
    ListSortOption.completion ||
    ListSortOption.added ||
    ListSortOption.release => isAscending ? l10n.sortOldest : l10n.sortLatest,
    ListSortOption.recommended =>
      isAscending ? l10n.sortBestLast : l10n.sortBestFirst,
    ListSortOption.score || ListSortOption.communityScore =>
      isAscending ? l10n.sortLowest : l10n.sortHighest,
    ListSortOption.remaining => isAscending ? l10n.sortFewest : l10n.sortMost,
    ListSortOption.title => isAscending ? l10n.sortAToZ : l10n.sortZToA,
    ListSortOption.nextEpisode =>
      isAscending ? l10n.sortSooner : l10n.sortLater,
    ListSortOption.length => isAscending ? l10n.sortShortest : l10n.sortLongest,
    ListSortOption.popularity => isAscending ? l10n.sortLeast : l10n.sortMost,
  };
}

extension ListQuickFilterLabel on ListQuickFilter {
  String label(AppLocalizations l10n) => switch (this) {
    ListQuickFilter.all => l10n.filterAll,
    ListQuickFilter.newEpisodes => l10n.filterNewEpisodes,
    ListQuickFilter.releasing => l10n.filterReleasing,
    ListQuickFilter.finished => l10n.filterFinished,
    ListQuickFilter.notYetReleased => l10n.filterNotYetReleased,
    ListQuickFilter.hiatus => l10n.filterHiatus,
  };
}

extension ListViewModeLabel on ListViewMode {
  String label(AppLocalizations l10n) => switch (this) {
    ListViewMode.list => l10n.viewModeDetailed,
    ListViewMode.compact => l10n.viewModeCompact,
    ListViewMode.grid => l10n.viewModeGrid,
  };
}

extension AppNavStyleLabel on AppNavStyle {
  String label(AppLocalizations l10n) => switch (this) {
    AppNavStyle.floating => l10n.navStyleFloating,
    AppNavStyle.fixed => l10n.navStyleFixed,
  };
}

extension AppScoreStyleLabel on AppScoreStyle {
  String label(AppLocalizations l10n) => switch (this) {
    AppScoreStyle.minimal => l10n.scoreStyleMinimal,
    AppScoreStyle.compact => l10n.scoreStyleCompact,
    AppScoreStyle.rank => l10n.scoreStyleRank,
  };
}

extension NotificationCategoryLabel on AniListNotificationCategory {
  String label(AppLocalizations l10n) => switch (this) {
    AniListNotificationCategory.all => l10n.notifCategoryAll,
    AniListNotificationCategory.activity => l10n.notifCategoryActivity,
    AniListNotificationCategory.airing => l10n.notifCategoryAiring,
    AniListNotificationCategory.follows => l10n.notifCategoryFollows,
    AniListNotificationCategory.media => l10n.notifCategoryMedia,
  };
}

extension MalFavoriteCategoryLabel on MalFavoriteCategory {
  String label(AppLocalizations l10n) => switch (this) {
    MalFavoriteCategory.anime => l10n.anime,
    MalFavoriteCategory.manga => l10n.manga,
    MalFavoriteCategory.character => l10n.characters,
    MalFavoriteCategory.staff => l10n.staff,
    MalFavoriteCategory.studio => l10n.studios,
  };
}

extension DuoAffinityLabel on DuoAffinityBreakdown {
  String confidenceLabel(AppLocalizations l10n) {
    if (scoredCount >= 8) return l10n.duoConfidenceHigh(scoredCount);
    if (scoredCount >= 3) return l10n.duoConfidenceMedium(scoredCount);
    if (scoredCount == 1) return l10n.duoConfidenceLowOne;
    return l10n.duoConfidenceLow(scoredCount);
  }
}

/// Sentence start for a list activity, e.g. "Watched ep. 5 of " (the view
/// appends the title). Unknown kinds fall back to AniList's own status text.
String listActivityPrefix(
  AppLocalizations l10n,
  ListActivityAction action,
  String statusText,
) {
  final range = action.range;
  // Decks join a marathon as "23 – 26"; single items keep "ep. 37–38".
  final isRange = range != null && range.contains(' – ');
  return switch (action.kind) {
    ListActivityKind.watched =>
      range == null
          ? l10n.activityWatched
          : isRange
          ? l10n.activityWatchedEps(range)
          : l10n.activityWatchedEp(range),
    ListActivityKind.read =>
      range == null
          ? l10n.activityRead
          : isRange
          ? l10n.activityReadChs(range)
          : l10n.activityReadCh(range),
    ListActivityKind.completed => l10n.activityCompleted,
    ListActivityKind.plansToRead => l10n.activityPlansToRead,
    ListActivityKind.plansToWatch => l10n.activityPlansToWatch,
    ListActivityKind.dropped => l10n.activityDropped,
    ListActivityKind.paused => l10n.activityPaused,
    ListActivityKind.other =>
      range == null ? '$statusText • ' : '$statusText ($range) • ',
  };
}

extension FeedActivityItemLabel on FeedActivityItem {
  String summaryPrefix(AppLocalizations l10n) {
    final current = action;
    return current == null
        ? statusText
        : listActivityPrefix(l10n, current, statusText);
  }
}

extension FeedActivityDeckGroupLabel on FeedActivityDeckGroup {
  /// [summaryPrefix] for a deck of several titles ("Plans to watch ").
  String titlesPrefix(AppLocalizations l10n) {
    final kind = action?.kind;
    return switch (kind) {
      null => latest.statusText,
      ListActivityKind.watched => l10n.feedDeckWatched,
      ListActivityKind.read => l10n.feedDeckRead,
      _ => listActivityPrefix(l10n, (
        kind: kind,
        range: null,
      ), latest.statusText),
    };
  }

  String summaryPrefix(AppLocalizations l10n) {
    final current = action;
    return current == null
        ? latest.statusText
        : listActivityPrefix(l10n, current, latest.statusText);
  }

  /// Short label for a row inside an expanded deck, e.g. "Ep. 33" or,
  /// for a title updated several times, "Ep. 31 – 33".
  String deckRowLabel(AppLocalizations l10n) {
    final current = action;
    if (current == null) return latest.statusText;
    final range = current.range;
    return switch (current.kind) {
      ListActivityKind.watched when range != null => l10n.feedDeckRowEp(range),
      ListActivityKind.read when range != null => l10n.feedDeckRowCh(range),
      ListActivityKind.other =>
        range == null ? latest.statusText : '${latest.statusText} ($range)',
      _ => listActivityPrefix(l10n, current, latest.statusText).trim(),
    };
  }
}

extension FollowingMediaGroupLabel on FollowingMediaGroup {
  /// Who is following this title: "You and Bob", "3 friends", or the only
  /// friend with their progress, "Bob • Ep. 11".
  String watchersLabel(AppLocalizations l10n) {
    final friend = entries.first;
    if (includesViewer) {
      return entries.length == 1
          ? l10n.youAndFriend(friend.user.name)
          : l10n.youAndCount(entries.length);
    }
    if (entries.length > 1) return l10n.friendsCount(entries.length);
    final where = friend.progress == 0
        ? l10n.notStartedYet
        : media.type == MediaType.manga
        ? l10n.chapterReached(friend.progress)
        : l10n.episodeReached(friend.progress);
    return '${friend.user.name} • $where';
  }
}

extension FeedFilterLabel on FeedFilter {
  String label(AppLocalizations l10n) => switch (this) {
    FeedFilter.all => l10n.feedFilterAll,
    FeedFilter.lists => l10n.feedFilterLists,
    FeedFilter.posts => l10n.feedFilterPosts,
  };
}

extension AppNotificationText on AppNotification {
  /// Text before the highlighted name/title ("Episode 24 of ").
  String headlinePrefix(AppLocalizations l10n) => switch (type) {
    'AIRING' =>
      episode != null ? l10n.notifEpisodeOf(episode!) : l10n.notifNewEpisodeOf,
    _ => '',
  };

  /// Text after the highlighted name/title (" started following you.").
  String headlineSuffix(AppLocalizations l10n) {
    final cleanedReason = reason?.trim();
    return switch (type) {
      'AIRING' => l10n.notifAired,
      'FOLLOWING' => l10n.notifFollowing,
      'FOLLOW_REQUEST' => l10n.notifFollowRequest,
      'FOLLOW_REQUEST_ACCEPTED' => l10n.notifFollowAccepted,
      'ACTIVITY_REPLY' => l10n.notifActivityReply,
      'ACTIVITY_REPLY_SUBSCRIBED' => l10n.notifActivityReplySubscribed,
      'ACTIVITY_LIKE' => l10n.notifActivityLike,
      'ACTIVITY_REPLY_LIKE' => l10n.notifActivityReplyLike,
      'ACTIVITY_MENTION' => l10n.notifActivityMention,
      'ACTIVITY_MESSAGE' => l10n.notifActivityMessage,
      'THREAD_COMMENT_MENTION' => l10n.notifThreadMention,
      'THREAD_COMMENT_REPLY' => l10n.notifThreadReply,
      'THREAD_SUBSCRIBED' => l10n.notifThreadSubscribed,
      'THREAD_COMMENT_LIKE' => l10n.notifThreadCommentLike,
      'THREAD_LIKE' => l10n.notifThreadLike,
      'RELATED_MEDIA_ADDITION' => l10n.notifRelatedAdded,
      'MEDIA_DATA_CHANGE' => l10n.notifDataChanged,
      'MEDIA_MERGE' => l10n.notifMerged,
      'MEDIA_DELETION' => l10n.notifDeleted,
      _ =>
        contextText.trim().isNotEmpty
            ? ' ${contextText.trim()}'
            : (cleanedReason != null && cleanedReason.isNotEmpty
                  ? ': $cleanedReason'
                  : l10n.notifGeneric),
    };
  }
}

extension MalImportStepText on AppLocalizations {
  /// Progress line for a MAL preview/import step.
  String malImportStep(MalImportStep step) {
    final isAnime = step.mediaType != MediaType.manga;
    final count = step.count ?? 0;
    final total = step.total ?? 0;
    final username = step.username ?? '';
    return switch (step.kind) {
      MalImportStepKind.queryingMal => malStepQueryingMal,
      MalImportStepKind.fetchingList =>
        isAnime
            ? malStepFetchingAnimeList(username)
            : malStepFetchingMangaList(username),
      MalImportStepKind.fetchingListCount =>
        isAnime
            ? malStepFetchingAnimeCount(count)
            : malStepFetchingMangaCount(count),
      MalImportStepKind.fetchingFavorites => malStepFetchingFavorites(username),
      MalImportStepKind.matchingFavorites => malStepMatchingFavorites,
      MalImportStepKind.starting => malStepStarting,
      MalImportStepKind.checkingList =>
        isAnime ? malStepCheckingAnime : malStepCheckingManga,
      MalImportStepKind.waitingRateLimit => malStepWaitingRateLimit(count),
      MalImportStepKind.mappingIds =>
        isAnime ? malStepMappingAnime(count) : malStepMappingManga(count),
      MalImportStepKind.importingList =>
        isAnime ? malStepImportingAnime : malStepImportingManga,
      MalImportStepKind.importingListCount =>
        isAnime
            ? malStepImportingAnimeCount(count, total)
            : malStepImportingMangaCount(count, total),
      MalImportStepKind.importingFavoritesCount =>
        malStepImportingFavoritesCount(count, total),
    };
  }
}

extension AppLanguageLabel on AppLanguage {
  /// Languages keep their own name in every language ("Español").
  String label(AppLocalizations l10n) => switch (this) {
    AppLanguage.system => l10n.languageSystem,
    AppLanguage.english => l10n.languageEnglish,
    AppLanguage.portuguese => l10n.languagePortuguese,
    AppLanguage.spanish => l10n.languageSpanish,
  };
}

extension ListMilestoneLabel on ListMilestone {
  /// Celebration line: "100 anime completed!".
  String message(AppLocalizations l10n) => switch ((kind, type)) {
    (ListMilestoneKind.completed, MediaType.anime) =>
      l10n.milestoneAnimeCompleted(value),
    (ListMilestoneKind.completed, MediaType.manga) =>
      l10n.milestoneMangaCompleted(value),
    (ListMilestoneKind.units, MediaType.anime) => l10n.milestoneEpisodesWatched(
      value,
    ),
    (ListMilestoneKind.units, MediaType.manga) => l10n.milestoneChaptersRead(
      value,
    ),
  };
}

/// An AniList score format (`AccountOptions.scoreFormats`), with an example.
String scoreFormatLabel(AppLocalizations l10n, String format) =>
    switch (format) {
      'POINT_100' => l10n.scoreFormat100,
      'POINT_10' => l10n.scoreFormat10,
      'POINT_5' => l10n.scoreFormat5,
      'POINT_3' => l10n.scoreFormat3,
      _ => l10n.scoreFormat10Decimal,
    };

/// An AniList title language; "stylised" ones read as their base language.
String titleLanguageLabel(AppLocalizations l10n, String language) =>
    switch (language.replaceAll('_STYLISED', '')) {
      'ENGLISH' => l10n.titleLanguageEnglish,
      'NATIVE' => l10n.titleLanguageNative,
      _ => l10n.titleLanguageRomaji,
    };

/// How AniList writes people's names.
String staffNameLanguageLabel(AppLocalizations l10n, String language) =>
    switch (language) {
      'ROMAJI' => l10n.staffNameRomaji,
      'NATIVE' => l10n.staffNameNative,
      _ => l10n.staffNameRomajiWestern,
    };

/// [label] without its example in brackets, for a row that shows the
/// value: "10 points, decimal (7.5/10)" → "10 points, decimal".
String withoutExample(String label) => label.split(' (').first;
