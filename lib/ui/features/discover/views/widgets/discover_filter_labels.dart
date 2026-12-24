import 'package:anix/ui/core/l10n/l10n.dart';

/// What Explore's filters read, by AniList's own names.
Map<String, String> discoverStatusLabels(AppLocalizations l10n) => {
  'RELEASING': l10n.mediaStatusReleasing,
  'FINISHED': l10n.mediaStatusFinished,
  'NOT_YET_RELEASED': l10n.comingSoon,
  'HIATUS': l10n.hiatus,
};

Map<String, String> discoverSortLabels(AppLocalizations l10n) => {
  'TRENDING_DESC': l10n.sortTrending,
  'POPULARITY_DESC': l10n.sortPopularity,
  'SCORE_DESC': l10n.sortTopScore,
  'START_DATE_DESC': l10n.sortNewest,
};
