import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/l10n/app_localizations.dart';

extension ForumThreadSortLabel on ForumThreadSort {
  String label(AppLocalizations l10n) => switch (this) {
    ForumThreadSort.recent => l10n.threadSortRecent,
    ForumThreadSort.newest => l10n.threadSortNewest,
    ForumThreadSort.mostReplied => l10n.threadSortMostReplied,
  };
}

extension ForumCommentSortLabel on ForumCommentSort {
  String label(AppLocalizations l10n) => switch (this) {
    ForumCommentSort.oldest => l10n.commentSortOldest,
    ForumCommentSort.newest => l10n.commentSortNewest,
  };
}

extension ForumCategoryLabel on ForumCategory {
  String label(AppLocalizations l10n) => switch (this) {
    ForumCategory.anime => l10n.forumCategoryAnime,
    ForumCategory.manga => l10n.forumCategoryManga,
    ForumCategory.releases => l10n.forumCategoryReleases,
    ForumCategory.recommendations => l10n.forumCategoryRecommendations,
    ForumCategory.news => l10n.forumCategoryNews,
    ForumCategory.general => l10n.forumCategoryGeneral,
    ForumCategory.lightNovels => l10n.forumCategoryLightNovels,
    ForumCategory.visualNovels => l10n.forumCategoryVisualNovels,
    ForumCategory.gaming => l10n.forumCategoryGaming,
    ForumCategory.music => l10n.forumCategoryMusic,
    ForumCategory.forumGames => l10n.forumCategoryForumGames,
    ForumCategory.events => l10n.forumCategoryEvents,
    ForumCategory.apps => l10n.forumCategoryApps,
    ForumCategory.listCustomisation => l10n.forumCategoryListCustomisation,
    ForumCategory.siteFeedback => l10n.forumCategorySiteFeedback,
    ForumCategory.bugReports => l10n.forumCategoryBugReports,
    ForumCategory.announcements => l10n.forumCategoryAnnouncements,
  };
}
