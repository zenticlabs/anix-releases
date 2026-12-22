import 'dart:async';
import 'dart:math';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/switch_fade.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:anix/ui/features/profile/views/profile_tab_contents.dart';
import 'package:anix/ui/features/profile/views/widgets/block_user_button.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_activity_slivers.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_hero_header.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_identity_block.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_stats_tab_content.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_sticky_tab_bar_delegate.dart';
import 'package:anix/ui/features/profile/views/widgets/user_profile_lists_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

class UserProfileView extends StatefulWidget {
  const UserProfileView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    required this.myListViewModel,
    required this.profileViewModel,
  });

  /// Owned by the route (`AppRoutes.userProfile`), not disposed here.
  final UserProfileViewModel viewModel;
  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;
  final ProfileViewModel profileViewModel;

  @override
  State<UserProfileView> createState() => _UserProfileViewState();
}

class _UserProfileViewState extends State<UserProfileView> {
  late final UserProfileViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  final ValueNotifier<bool> _tabBarPinned = ValueNotifier(false);
  int _heroPick = Random().nextInt(1 << 16);
  final TextEditingController _listSearchController = TextEditingController();

  /// 0 overview, 1 activity, 2 lists, 3 stats, 4 favorites.
  int _tab = 0;
  MediaType _statsType = MediaType.anime;
  bool _aboutExpanded = false;
  final Set<int> _addingPlanMediaIds = <int>{};

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel..loadProfile();
    _scrollController.addListener(_updateTabBarPinned);
    if (widget.authViewModel.session.isAuthenticated &&
        widget.profileViewModel.profile == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.profileViewModel.loadViewer();
      });
    }
  }

  double get _collapseOffset =>
      _headerKey.currentContext?.size?.height ?? 360.0;

  void _updateTabBarPinned() {
    if (!_scrollController.hasClients) return;
    _tabBarPinned.value = _scrollController.offset >= _collapseOffset - 0.5;
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateTabBarPinned);
    _tabBarPinned.dispose();
    _scrollController.dispose();
    _listSearchController.dispose();
    super.dispose();
  }

  void _openDetails(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openCompare(String name) {
    AppRoutes.duo(context, name);
  }

  Future<bool> _openExternalUrl(String rawUrl) =>
      openExternalLink(context, rawUrl);

  Future<void> _handleFollow() async {
    unawaited(HapticFeedback.lightImpact());
    try {
      await _viewModel.toggleFollow();
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _handleLike(FeedActivityItem item) async {
    unawaited(HapticFeedback.lightImpact());
    try {
      await _viewModel.toggleLike(item);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _quickAddToPlanning(Media media) async {
    if (_addingPlanMediaIds.contains(media.id)) return;
    _addingPlanMediaIds.add(media.id);
    unawaited(HapticFeedback.lightImpact());
    try {
      await widget.myListViewModel.saveEntry(
        mediaId: media.id,
        status: MediaListStatus.planning,
        progress: 0,
      );
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.savedToYourList(media.title.userPreferred),
          type: AppSnackBarType.success,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      _addingPlanMediaIds.remove(media.id);
    }
  }

  void _openUserProfile(String username) {
    final cleaned = username.trim().replaceFirst(RegExp(r'^@+'), '');
    if (cleaned.isEmpty ||
        cleaned.toLowerCase() == _viewModel.username.trim().toLowerCase()) {
      return;
    }
    AppRoutes.userProfile(context, cleaned);
  }

  Future<void> _openActivityReplies(FeedActivityItem item) async {
    await AppRoutes.activityReplies(
      context,
      item: item,
      onSelectUser: _openUserProfile,
      onSelectMedia: _openDetails,
    );
  }

  void _selectTab(int next) {
    if (_tab == next) return;
    setState(() => _tab = next);
    if (next == 2) {
      _viewModel.loadUserList(_viewModel.listType);
    } else if (next == 3 && _viewModel.listFor(_statsType).isEmpty) {
      _viewModel.loadUserList(_statsType);
    }
    // Keep the tab bar pinned at the top when switching from deep down.
    final collapseOffset = _collapseOffset;
    if (_scrollController.hasClients &&
        _scrollController.offset > collapseOffset) {
      _scrollController.jumpTo(collapseOffset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.authViewModel.session;

    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        widget.myListViewModel,
        widget.profileViewModel,
      ]),
      builder: (context, _) {
        final data = _viewModel.data;
        final profile = data?.profile;

        if (_viewModel.isLoading && data == null) {
          return Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            appBar: AppBar(
              backgroundColor: AppTheme.amoledBlack,
              title: Text('@${_viewModel.username}'),
            ),
            body: const ProfileSkeleton(),
          );
        }

        final error = _viewModel.error;
        if (error != null && data == null) {
          final notFound =
              error is AniListException &&
              error.code == AniListErrorCode.userNotFound;
          return Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            appBar: AppBar(
              backgroundColor: AppTheme.amoledBlack,
              title: Text('@${_viewModel.username}'),
            ),
            body: ErrorEmptyState(
              pose: SuriPose.forError(error),
              title: notFound
                  ? context.l10n.profileNotFound
                  : context.l10n.profileLoadError,
              message: context.l10n.errorText(error),
              actionLabel: context.l10n.tryAgain,
              onAction: () => _viewModel.loadProfile(force: true),
            ),
          );
        }

        if (data == null || profile == null) return const SizedBox.shrink();

        final isOwnProfile =
            session.isAuthenticated &&
            session.username.toLowerCase() == profile.name.toLowerCase();
        final myProfile = widget.profileViewModel.profile;
        final myFavAnimeIds = myProfile?.favouriteAnimeIds ?? const <int>{};
        final myFavMangaIds = myProfile?.favouriteMangaIds ?? const <int>{};
        final myFavCharIds = myProfile?.favouriteCharacterIds ?? const <int>{};

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: RefreshIndicator(
            onRefresh: () async {
              setState(() => _heroPick++);
              await _viewModel.loadProfile(force: true);
              if (_tab == 2) {
                await _viewModel.loadUserList(_viewModel.listType, force: true);
              } else if (_tab == 3) {
                await _viewModel.loadUserList(_statsType, force: true);
              }
            },
            child: CustomScrollView(
              controller: _scrollController,
              scrollCacheExtent: const ScrollCacheExtent.pixels(600),
              slivers: [
                SliverToBoxAdapter(
                  child: ProfileHeroHeader(
                    key: _headerKey,
                    bannerUrl: profile.bannerUrl,
                    fallbackCoverUrl: data.favourites.anime.isEmpty
                        ? null
                        : data
                              .favourites
                              .anime[_heroPick % data.favourites.anime.length]
                              .bestCover,
                    avatarUrl: profile.avatarUrl,
                    leading: const BackButton(),
                    actions: [
                      if (session.isAuthenticated &&
                          !isOwnProfile &&
                          data.siteUrl != null &&
                          data.siteUrl!.isNotEmpty)
                        BlockUserButton(
                          name: profile.name,
                          siteUrl: data.siteUrl!,
                          isBlocked: data.isBlocked,
                          onReturn: () => _viewModel.loadProfile(force: true),
                        ),
                      if (data.siteUrl != null && data.siteUrl!.isNotEmpty)
                        IconButton(
                          onPressed: () => _openExternalUrl(data.siteUrl!),
                          icon: const Icon(AppIcons.openExternal, size: 20),
                          tooltip: context.l10n.openOnAniList,
                        ),
                    ],
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_viewModel.error != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: InlineErrorBanner(
                              error: _viewModel.error!,
                              showsSaved: true,
                              onRetry: () =>
                                  _viewModel.loadProfile(force: true),
                            ),
                          ),
                        ProfileIdentityBlock(
                          centered: true,
                          data: data,
                          isOwnProfile: isOwnProfile,
                          aboutExpanded: _aboutExpanded,
                          onToggleAbout: () =>
                              setState(() => _aboutExpanded = !_aboutExpanded),
                          onTapFollowers: () => AppRoutes.userConnections(
                            context,
                            userId: profile.id,
                            username: profile.name,
                            followersCount: data.followersCount,
                            followingCount: data.followingCount,
                            initialShowFollowers: true,
                            onSelectProfile: _openUserProfile,
                            onSelectCompare: _openCompare,
                          ),
                          onTapFollowing: () => AppRoutes.userConnections(
                            context,
                            userId: profile.id,
                            username: profile.name,
                            followersCount: data.followersCount,
                            followingCount: data.followingCount,
                            initialShowFollowers: false,
                            onSelectProfile: _openUserProfile,
                            onSelectCompare: _openCompare,
                          ),
                          isTogglingFollow: _viewModel.isTogglingFollow,
                          onToggleFollow:
                              session.isAuthenticated && !isOwnProfile
                              ? _handleFollow
                              : null,
                          onTapCompare: session.isAuthenticated && !isOwnProfile
                              ? () => _openCompare(profile.name)
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileStickyTabBarDelegate(
                    tabs: [
                      context.l10n.overview,
                      context.l10n.activityCountTab(data.activities.length),
                      context.l10n.lists,
                      context.l10n.stats,
                    ],
                    selectedIndex: _tab.clamp(0, 3),
                    onSelect: _selectTab,
                    solidBackground: _tabBarPinned,
                    topInset: MediaQuery.paddingOf(context).top,
                    extent:
                        52 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(1.0).clamp(1.0, 1.5),
                  ),
                ),
                SwitchFade(
                  value: _tab,
                  builder: (context, opacity) => SliverFadeTransition(
                    opacity: opacity,
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        if (_tab == 0)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                14,
                                16,
                                32,
                              ),
                              child: ProfileOverviewTabContent(
                                data: data,
                                isOwnProfile: isOwnProfile,
                                myFavAnimeIds: myFavAnimeIds,
                                myFavMangaIds: myFavMangaIds,
                                myFavCharIds: myFavCharIds,
                                isMediaInMyList: (id) =>
                                    widget.myListViewModel.findEntry(id) !=
                                    null,
                                onTapMedia: _openDetails,
                                onTapCharacter: (ch) =>
                                    AppRoutes.characterDetail(
                                      context,
                                      character: ch,
                                      isSharedFavourite: myFavCharIds.contains(
                                        ch.id,
                                      ),
                                      onSelectMedia: _openDetails,
                                      onOpenUrl: _openExternalUrl,
                                    ),
                                onTapSeeStats: () => _selectTab(3),
                                onOpenUrl: _openExternalUrl,
                                animeEntries: _viewModel.listFor(
                                  MediaType.anime,
                                ),
                                mangaEntries: _viewModel.listFor(
                                  MediaType.manga,
                                ),
                              ),
                            ),
                          )
                        else if (_tab == 1)
                          ...buildProfileActivitySlivers(
                            context: context,
                            activities: data.activities,
                            hasNextPage: data.activitiesHasNextPage,
                            selectedFilter: _viewModel.activityFilter,
                            isLoadingFilter: _viewModel.isLoadingActivities,
                            isLoadingMore: _viewModel.isLoadingMoreActivities,
                            isOwnProfile: false,
                            onSelectFilter: _viewModel.setActivityFilter,
                            onLoadMore: _viewModel.loadMoreActivities,
                            onTapMedia: _openDetails,
                            onToggleLike: _handleLike,
                            onTapCard: _openActivityReplies,
                            onTapComment: _openActivityReplies,
                            activityError: context.l10n.errorTextOrNull(
                              _viewModel.activityError,
                            ),
                          )
                        else if (_tab == 2)
                          UserProfileListsSection(
                            viewModel: _viewModel,
                            data: data,
                            searchController: _listSearchController,
                            myListViewModel: widget.myListViewModel,
                            canQuickAdd:
                                session.isAuthenticated && !isOwnProfile,
                            myScoreFormat:
                                widget.profileViewModel.profile?.scoreFormat ??
                                'POINT_10_DECIMAL',
                            useDynamicCoverTheme: session.useDynamicCoverTheme,
                            onOpenMedia: _openDetails,
                            onQuickAdd: _quickAddToPlanning,
                          )
                        else
                          ...buildProfileStatsSlivers(
                            context: context,
                            profile: profile,
                            statsType: _statsType,
                            entries: _viewModel.listFor(_statsType),
                            isLoadingEntries: _viewModel.isLoadingList(
                              _statsType,
                            ),
                            isOwnProfile: false,
                            onTapMedia: _openDetails,
                            onChangeStatsType: (next) {
                              setState(() => _statsType = next);
                              if (_viewModel.listFor(next).isEmpty) {
                                _viewModel.loadUserList(next);
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        );
      },
    );
  }
}
