import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/profile_stats_analytics.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_hot_takes_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_release_years_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_score_distribution_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_stats_hero_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_status_breakdown_card.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/profile_top_picks_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

List<Widget> _buildProfileStatsCards({
  required BuildContext context,
  required UserProfile profile,
  required MediaType statsType,
  required ValueChanged<MediaType> onChangeStatsType,
  List<MediaListEntry> entries = const [],
  ValueChanged<Media>? onTapMedia,
  bool isLoadingEntries = false,
  bool isOwnProfile = true,
}) {
  final rawStats = statsType == MediaType.anime
      ? profile.animeStats
      : profile.mangaStats;
  final stats = ProfileStatsAnalytics.resolveStats(
    apiStats: rawStats,
    entries: entries,
    scoreFormat: profile.scoreFormat,
    mediaType: statsType,
  );
  final hotTakes = entries.isNotEmpty
      ? ProfileStatsAnalytics.computeHotTakes(
          entries: entries,
          scoreFormat: profile.scoreFormat,
        )
      : (lovedMore: const <HotTakeEntry>[], likedLess: const <HotTakeEntry>[]);
  final categories = _topPicks(
    context.l10n,
    stats,
    entries,
    profile,
    statsType,
  );
  final l10n = context.l10n;
  // Planned titles count only among the statuses.
  final isEmpty = stats.count == 0 && stats.statuses.isEmpty;

  return [
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final type in MediaType.values) ...[
          if (type != MediaType.values.first) const SizedBox(width: 6),
          PillTab(
            label: type == MediaType.anime ? l10n.anime : l10n.manga,
            active: statsType == type,
            minHeight: 38,
            onTap: () {
              if (statsType == type) return;
              HapticFeedback.selectionClick();
              onChangeStatsType(type);
            },
          ),
        ],
      ],
    ),
    if (isEmpty && isLoadingEntries)
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      )
    else if (isEmpty)
      ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: statsType == MediaType.anime
            ? context.l10n.noAnimeStats
            : context.l10n.noMangaStats,
        message: statsType == MediaType.anime
            ? context.l10n.noAnimeStatsMessage
            : context.l10n.noMangaStatsMessage,
      )
    else ...[
      ProfileStatsHeroCard(stats: stats, mediaType: statsType),
      if (stats.statuses.isNotEmpty)
        ProfileStatusBreakdownCard(
          key: ValueKey('status_$statsType'),
          statuses: stats.statuses,
          mediaType: statsType,
        ),
      if (stats.scores.isNotEmpty || entries.any((e) => e.score > 0))
        ProfileScoreDistributionCard(
          key: ValueKey('scores_$statsType'),
          scores: stats.scores,
          entries: entries,
          scoreFormat: profile.scoreFormat,
          mediaType: statsType,
        ),
      if (categories.isNotEmpty)
        ProfileTopPicksCard(
          key: ValueKey('picks_$statsType'),
          title: !isOwnProfile
              ? l10n.statsMostSeenOther
              : statsType == MediaType.anime
              ? l10n.statsMostWatched
              : l10n.statsMostRead,
          categories: categories,
          countLegend: !isOwnProfile
              ? null
              : statsType == MediaType.anime
              ? l10n.statsLegendWatched
              : l10n.statsLegendRead,
          meanLegend: isOwnProfile ? l10n.statsLegendLiked : null,
        ),
      if (hotTakes.lovedMore.isNotEmpty || hotTakes.likedLess.isNotEmpty)
        ProfileHotTakesCard(
          key: ValueKey('hottakes_$statsType'),
          lovedMore: hotTakes.lovedMore,
          likedLess: hotTakes.likedLess,
          ownerName: isOwnProfile ? null : profile.name,
          onTapMedia: onTapMedia,
        ),
      if (stats.releaseYears.isNotEmpty)
        ProfileReleaseYearsCard(
          key: ValueKey('years_$statsType'),
          years: stats.releaseYears,
          mediaType: statsType,
        ),
    ],
  ];
}

/// The tabs of [ProfileTopPicksCard] that have data.
List<TopPicksCategory> _topPicks(
  AppLocalizations l10n,
  MediaStatsSummary stats,
  List<MediaListEntry> entries,
  UserProfile profile,
  MediaType type,
) {
  final sources = ProfileStatsAnalytics.buildSourceStats(
    entries: entries,
    scoreFormat: profile.scoreFormat,
  );
  final animation = stats.studios.where((s) => s.isAnimationStudio).toList();
  final studios = animation.isNotEmpty ? animation : stats.studios;
  List<TopPick> sorted(Iterable<TopPick> picks, {int limit = 10}) =>
      (picks.toList()..sort((a, b) => b.count.compareTo(a.count)))
          .take(limit)
          .toList();

  final categories = <TopPicksCategory>[
    (
      label: l10n.genres,
      chart: TopPicksChart.radar,
      picks: sorted([
        for (final g in stats.genres)
          (label: g.genre, count: g.count, meanScore: g.meanScore),
      ]),
    ),
    (
      label: l10n.statsSource,
      chart: TopPicksChart.donut,
      picks: sorted([
        for (final s in sources)
          (
            label: mediaSourceLabel(l10n, s.key),
            count: s.count,
            meanScore: s.meanScore,
          ),
      ]),
    ),
    (
      label: l10n.formats,
      chart: TopPicksChart.donut,
      picks: sorted([
        for (final f in stats.formats)
          (
            label: mediaFormatLabel(l10n, f.format, fallbackType: type),
            count: f.count,
            meanScore: f.meanScore,
          ),
      ]),
    ),
    if (type == MediaType.anime)
      (
        label: l10n.statsStudios,
        chart: TopPicksChart.bubbles,
        picks: sorted([
          for (final s in studios)
            (label: s.name, count: s.count, meanScore: s.meanScore),
        ], limit: 20),
      ),
  ];
  return categories.where((c) => c.picks.isNotEmpty).toList();
}

List<Widget> buildProfileStatsSlivers({
  required BuildContext context,
  required UserProfile profile,
  required MediaType statsType,
  required ValueChanged<MediaType> onChangeStatsType,
  List<MediaListEntry> entries = const [],
  ValueChanged<Media>? onTapMedia,
  bool isLoadingEntries = false,
  bool isOwnProfile = true,
}) {
  final cards = _buildProfileStatsCards(
    context: context,
    profile: profile,
    statsType: statsType,
    onChangeStatsType: onChangeStatsType,
    entries: entries,
    onTapMedia: onTapMedia,
    isLoadingEntries: isLoadingEntries,
    isOwnProfile: isOwnProfile,
  );
  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      sliver: SliverList.separated(
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, index) => cards[index],
      ),
    ),
  ];
}
