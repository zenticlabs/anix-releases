import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/profile_stats_analytics.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_activity_heatmap.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_clean_poster_card.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_genre_overview_card.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_milestones_summary_row.dart';
import 'package:flutter/material.dart';

class ProfileOverviewTabContent extends StatelessWidget {
  const ProfileOverviewTabContent({
    super.key,
    required this.data,
    required this.isOwnProfile,
    required this.myFavAnimeIds,
    required this.myFavMangaIds,
    required this.myFavCharIds,
    required this.isMediaInMyList,
    required this.onTapMedia,
    required this.onTapCharacter,
    required this.onTapStaff,
    required this.onTapSeeStats,
    this.onOpenUrl,
    this.animeEntries = const [],
    this.mangaEntries = const [],
    this.header,
  });

  final FullUserProfileData data;
  final bool isOwnProfile;
  final Set<int> myFavAnimeIds;
  final Set<int> myFavMangaIds;
  final Set<int> myFavCharIds;
  final bool Function(int mediaId) isMediaInMyList;
  final ValueChanged<Media> onTapMedia;
  final ValueChanged<UserCharacterFavourite> onTapCharacter;
  final ValueChanged<UserStaffFavourite> onTapStaff;
  final VoidCallback onTapSeeStats;
  final ValueChanged<String>? onOpenUrl;
  final List<MediaListEntry> animeEntries;
  final List<MediaListEntry> mangaEntries;

  /// Above the numbers.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final profile = data.profile;
    final favs = data.favourites;
    final animeStats = ProfileStatsAnalytics.resolveStats(
      apiStats: profile.animeStats,
      entries: animeEntries,
      scoreFormat: profile.scoreFormat,
      mediaType: MediaType.anime,
    );
    final mangaStats = ProfileStatsAnalytics.resolveStats(
      apiStats: profile.mangaStats,
      entries: mangaEntries,
      scoreFormat: profile.scoreFormat,
      mediaType: MediaType.manga,
    );
    final useAnimeGenres = animeStats.genres.isNotEmpty;
    final topGenres = useAnimeGenres ? animeStats.genres : mangaStats.genres;
    final genreTotalCount = useAnimeGenres
        ? animeStats.count
        : mangaStats.count;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?header,
        ProfileMilestonesSummaryRow(
          animeStats: animeStats,
          mangaStats: mangaStats,
        ),
        if (profile.activityHistory.isNotEmpty) ...[
          const SizedBox(height: 14),
          ProfileActivityHeatmap(history: profile.activityHistory),
        ],
        if (topGenres.isNotEmpty) ...[
          const SizedBox(height: 14),
          ProfileGenreOverviewCard(
            genres: topGenres,
            totalMediaCount: genreTotalCount,
            onTapSeeAll: onTapSeeStats,
          ),
        ],
        if (!favs.isEmpty) ...[
          const SizedBox(height: 18),
          Text(context.l10n.favorites, style: AppTheme.subSectionTitleStyle),
          if (favs.anime.isNotEmpty) ...[
            const SizedBox(height: 8),
            _titleRow(context.l10n.anime, favs.anime, myFavAnimeIds),
          ],
          if (favs.manga.isNotEmpty) ...[
            const SizedBox(height: 12),
            _titleRow(context.l10n.manga, favs.manga, myFavMangaIds),
          ],
          if (favs.characters.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FavouriteRow(
              label: context.l10n.characters,
              height: 138,
              itemCount: favs.characters.length,
              itemBuilder: (_, index) {
                final ch = favs.characters[index];
                return ProfileCleanPosterCard(
                  imageUrl: ch.imageUrl,
                  title: ch.name,
                  width: 78,
                  aspectRatio: 0.74,
                  isShared: !isOwnProfile && myFavCharIds.contains(ch.id),
                  compactSharedBadge: true,
                  onTap: () => onTapCharacter(ch),
                );
              },
            ),
          ],
          if (favs.staff.isNotEmpty) ...[
            const SizedBox(height: 12),
            _FavouriteRow(
              label: context.l10n.staff,
              height: 138,
              itemCount: favs.staff.length,
              itemBuilder: (_, index) {
                final st = favs.staff[index];
                return ProfileCleanPosterCard(
                  imageUrl: st.imageUrl,
                  title: st.name,
                  width: 78,
                  aspectRatio: 0.74,
                  onTap: () => onTapStaff(st),
                );
              },
            ),
          ],
          if (favs.studios.isNotEmpty) ...[
            const SizedBox(height: 12),
            _MiniLabel(context.l10n.studios),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: favs.studios.map((studio) {
                return InkWell(
                  onTap:
                      studio.siteUrl != null &&
                          studio.siteUrl!.isNotEmpty &&
                          onOpenUrl != null
                      ? () => onOpenUrl!(studio.siteUrl!)
                      : null,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          studio.isAnimationStudio
                              ? AppIcons.studio
                              : AppIcons.company,
                          size: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            studio.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ],
    );
  }

  Widget _titleRow(String label, List<Media> titles, Set<int> mine) =>
      _FavouriteRow(
        label: label,
        height: 130,
        itemCount: titles.length,
        itemBuilder: (_, index) {
          final m = titles[index];
          return ProfileCleanPosterCard(
            imageUrl: m.bestCover,
            width: 90,
            isShared: !isOwnProfile && mine.contains(m.id),
            inMyList: !isOwnProfile && isMediaInMyList(m.id),
            onTap: () => onTapMedia(m),
          );
        },
      );
}

class _FavouriteRow extends StatelessWidget {
  const _FavouriteRow({
    required this.label,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
  });

  final String label;
  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _MiniLabel(label),
      const SizedBox(height: 6),
      SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: itemCount,
          separatorBuilder: (_, _) => const SizedBox(width: 9),
          itemBuilder: itemBuilder,
        ),
      ),
    ],
  );
}

class _MiniLabel extends StatelessWidget {
  const _MiniLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: AppTheme.textSecondary,
      ),
    );
  }
}
