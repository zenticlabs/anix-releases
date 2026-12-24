import 'dart:async';
import 'dart:math';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_part.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/switch_fade.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/views/profile_tab_contents.dart';
import 'package:anix/ui/features/profile/views/widgets/edit_profile_images_sheet.dart';
import 'package:anix/ui/features/profile/views/widgets/own_profile_header.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_activity_slivers.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_guest_body.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_stats_tab_content.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_sticky_tab_bar_delegate.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_tab_shell.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_year_recap_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    required this.myListViewModel,
    this.scrollController,
  });

  final ProfileViewModel viewModel;
  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;

  /// The shell's, to bring the tab back to its top; null: its own.
  final ScrollController? scrollController;

  @override
  State<ProfileView> createState() => ProfileViewState();
}

class ProfileViewState extends State<ProfileView> {
  late final ScrollController _scrollController =
      widget.scrollController ?? ScrollController();
  final GlobalKey _headerKey = GlobalKey();

  /// Whether activities are being picked: going back leaves that first.
  bool get isSelecting => _selectedActivityIds.isNotEmpty;
  final ValueNotifier<bool> _tabBarPinned = ValueNotifier(false);

  /// Which favourite's cover fills the header when there's no banner:
  /// a new pick per visit and per refresh, so it isn't always the first.
  int _heroPick = Random().nextInt(1 << 16);

  /// 0 overview, 1 activity, 2 stats.
  int _tab = 0;
  MediaType _statsType = MediaType.anime;
  bool _aboutExpanded = false;
  final Set<int> _selectedActivityIds = <int>{};
  bool _isDeletingSelected = false;

  /// Set while the user edits their avatar/banner on AniList's site, so the
  /// profile reloads when they come back.
  bool _reloadOnResume = false;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () {
      if (!_reloadOnResume) return;
      _reloadOnResume = false;
      unawaited(widget.viewModel.loadProfile(force: true));
    },
  );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateTabBarPinned);
    _lifecycle; // starts listening
  }

  double get _collapseOffset {
    return _headerKey.currentContext?.size?.height ?? 360.0;
  }

  void _updateTabBarPinned() {
    if (!_scrollController.hasClients) return;
    _tabBarPinned.value = _scrollController.offset >= _collapseOffset - 0.5;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scrollController.removeListener(_updateTabBarPinned);
    _tabBarPinned.dispose();
    if (widget.scrollController == null) _scrollController.dispose();
    super.dispose();
  }

  void _selectTab(int next) {
    if (_tab == next) return;
    setState(() {
      _tab = next;
      if (next != 1) _selectedActivityIds.clear();
    });
    if (next == 2 &&
        widget.authViewModel.session.isAuthenticated &&
        !widget.myListViewModel.hasLoadedType(_statsType) &&
        !widget.myListViewModel.isLoading) {
      widget.myListViewModel.loadLists(both: true);
    }
    // Keep the tab bar pinned at the top when switching from deep down.
    final collapseOffset = _collapseOffset;
    if (_scrollController.hasClients &&
        _scrollController.offset > collapseOffset) {
      _scrollController.jumpTo(collapseOffset);
    }
  }

  void _openSettings() {
    AppRoutes.settings(context, onOpenMalImport: _openMalImport);
  }

  Future<void> _openMalImport() async {
    final didImport = await AppRoutes.malImport(context);

    if (didImport == true && mounted) {
      unawaited(
        widget.myListViewModel.loadLists(both: true, forceRefresh: true),
      );
      unawaited(widget.viewModel.loadProfile(force: true));
      showAppSnackBar(
        context,
        context.l10n.malImportSynced,
        type: AppSnackBarType.success,
      );
    }
  }

  void _openDetails(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openUserProfile(String username) {
    final cleaned = username.trim().replaceFirst(RegExp(r'^@+'), '');
    if (cleaned.isEmpty) return;
    final myName = widget.authViewModel.session.username.trim();
    if (myName.isNotEmpty && cleaned.toLowerCase() == myName.toLowerCase()) {
      return;
    }
    AppRoutes.userProfile(context, cleaned);
  }

  void _openCompare(String username) {
    final cleaned = username.trim().replaceFirst(RegExp(r'^@+'), '');
    if (cleaned.isEmpty) return;
    AppRoutes.duo(context, cleaned);
  }

  Future<bool> _openExternalUrl(String rawUrl) =>
      openExternalLink(context, rawUrl);

  Future<void> _editProfileImages() async {
    final go = await showEditProfileImagesSheet(context);
    if (go != true || !mounted) return;
    _reloadOnResume = await _openExternalUrl(AppConfig.aniListSettingsUrl);
  }

  Future<void> _handleLike(FeedActivityItem item) async {
    unawaited(HapticFeedback.lightImpact());
    try {
      await widget.viewModel.toggleLike(item);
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

  void _toggleActivitySelection(FeedActivityItem item) {
    if (_isDeletingSelected) return;
    HapticFeedback.mediumImpact();
    setState(() {
      if (!_selectedActivityIds.add(item.id)) {
        _selectedActivityIds.remove(item.id);
      }
    });
  }

  Future<void> _deleteSelectedActivities(
    List<FeedActivityItem> allItems,
  ) async {
    if (_selectedActivityIds.isEmpty || _isDeletingSelected) return;
    final targets = allItems
        .where((a) => _selectedActivityIds.contains(a.id))
        .toList();
    if (targets.isEmpty) {
      setState(_selectedActivityIds.clear);
      return;
    }
    final confirmed = await confirmDeleteActivityDialog(
      context,
      count: targets.length,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isDeletingSelected = true);
    var failedCount = 0;
    for (final item in targets) {
      try {
        await widget.viewModel.deleteActivity(item);
        _selectedActivityIds.remove(item.id);
      } catch (_) {
        failedCount++;
      }
    }
    if (!mounted) return;
    setState(() => _isDeletingSelected = false);
    if (failedCount > 0) {
      showAppSnackBar(
        context,
        failedCount == 1
            ? context.l10n.deleteOneActivityFailed
            : context.l10n.deleteActivitiesFailed(failedCount),
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _openActivityReplies(FeedActivityItem item) async {
    await AppRoutes.activityReplies(
      context,
      item: item,
      canDelete: true,
      onSelectUser: _openUserProfile,
      onSelectMedia: _openDetails,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.authViewModel,
        widget.myListViewModel,
      ]),
      builder: (context, _) {
        final vm = widget.viewModel;
        final session = widget.authViewModel.session;
        final data = vm.data;
        final profile = data?.profile;

        if (!session.isAuthenticated) {
          return ProfileTabShell(
            onOpenSettings: _openSettings,
            child: ProfileGuestBody(
              isLoading: widget.authViewModel.isLoading,
              onLogin: widget.authViewModel.launchAniListOAuth,
            ),
          );
        }

        if (vm.isLoading && data == null) {
          return ProfileTabShell(
            onOpenSettings: _openSettings,
            child: const ProfileSkeleton(),
          );
        }

        if (vm.error != null && data == null) {
          return ProfileTabShell(
            onOpenSettings: _openSettings,
            child: ErrorEmptyState(
              pose: SuriPose.forError(vm.error!),
              title: context.l10n.profileLoadError,
              message: context.l10n.errorText(vm.error!),
              actionLabel: context.l10n.tryAgain,
              onAction: () => vm.loadProfile(force: true),
            ),
          );
        }

        if (data == null || profile == null) return const SizedBox.shrink();

        return PopScope(
          canPop: _selectedActivityIds.isEmpty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _selectedActivityIds.isNotEmpty) {
              setState(_selectedActivityIds.clear);
            }
          },
          child: TabParts(
            child: Scaffold(
              // The shell's own black shows, so that two tabs can blend.
              backgroundColor: Colors.transparent,
              body: RefreshIndicator(
                onRefresh: () async {
                  setState(() => _heroPick++);
                  await Future.wait([
                    vm.loadProfile(force: true),
                    if (_tab == 2)
                      widget.myListViewModel.loadLists(
                        both: true,
                        forceRefresh: true,
                      ),
                  ]);
                },
                child: CustomScrollView(
                  controller: _scrollController,
                  scrollCacheExtent: const ScrollCacheExtent.pixels(600),
                  slivers: [
                    SliverToBoxAdapter(
                      child: OwnProfileHeader(
                        key: _headerKey,
                        data: data,
                        heroPick: _heroPick,
                        error: vm.error,
                        onRetry: () => vm.loadProfile(force: true),
                        isAboutExpanded: _aboutExpanded,
                        onToggleAbout: () =>
                            setState(() => _aboutExpanded = !_aboutExpanded),
                        onOpenSettings: _openSettings,
                        onTapAvatar: _editProfileImages,
                        onOpenUrl: _openExternalUrl,
                        onOpenUser: _openUserProfile,
                        onCompare: _openCompare,
                      ),
                    ),
                    TabPart.sliver(
                      TabPartKind.rest,
                      child: SliverPersistentHeader(
                        pinned: true,
                        delegate: ProfileStickyTabBarDelegate(
                          tabs: [
                            context.l10n.overview,
                            context.l10n.activity,
                            context.l10n.stats,
                          ],
                          selectedIndex: _tab.clamp(0, 2),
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
                    ),
                    TabPart.sliver(
                      TabPartKind.rest,
                      child: SwitchFade(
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
                                      isOwnProfile: true,
                                      header: ProfileYearRecapRow(
                                        profile: profile,
                                        myListViewModel: widget.myListViewModel,
                                      ),
                                      myFavAnimeIds: profile.favouriteAnimeIds,
                                      myFavMangaIds: profile.favouriteMangaIds,
                                      myFavCharIds:
                                          profile.favouriteCharacterIds,
                                      isMediaInMyList: (id) =>
                                          widget.myListViewModel.findEntry(
                                            id,
                                          ) !=
                                          null,
                                      onTapMedia: _openDetails,
                                      onTapCharacter: (ch) =>
                                          AppRoutes.character(context, ch),
                                      onTapStaff: (person) =>
                                          AppRoutes.staff(context, person),
                                      onTapSeeStats: () => _selectTab(2),
                                      onOpenUrl: _openExternalUrl,
                                      animeEntries: widget.myListViewModel
                                          .entriesFor(MediaType.anime),
                                      mangaEntries: widget.myListViewModel
                                          .entriesFor(MediaType.manga),
                                    ),
                                  ),
                                )
                              else if (_tab == 1)
                                ...buildProfileActivitySlivers(
                                  context: context,
                                  activities: data.activities,
                                  hasNextPage: data.activitiesHasNextPage,
                                  selectedFilter: vm.activityFilter,
                                  isLoadingFilter: vm.isLoadingActivities,
                                  isLoadingMore: vm.isLoadingMoreActivities,
                                  isOwnProfile: true,
                                  onSelectFilter: vm.setActivityFilter,
                                  onLoadMore: vm.loadMoreActivities,
                                  onTapMedia: _openDetails,
                                  onToggleLike: _handleLike,
                                  onTapCard: _openActivityReplies,
                                  onTapComment: _openActivityReplies,
                                  selectedIds: _selectedActivityIds,
                                  isDeletingSelected: _isDeletingSelected,
                                  onToggleSelect: _toggleActivitySelection,
                                  onCancelSelection: () =>
                                      setState(_selectedActivityIds.clear),
                                  onDeleteSelected: () =>
                                      _deleteSelectedActivities(
                                        data.activities,
                                      ),
                                  activityError: context.l10n.errorTextOrNull(
                                    vm.activityError,
                                  ),
                                )
                              else
                                ...buildProfileStatsSlivers(
                                  context: context,
                                  profile: profile,
                                  statsType: _statsType,
                                  entries: widget.myListViewModel.entriesFor(
                                    _statsType,
                                  ),
                                  isLoadingEntries:
                                      widget.myListViewModel.isLoading &&
                                      !widget.myListViewModel.hasLoadedType(
                                        _statsType,
                                      ),
                                  onTapMedia: _openDetails,
                                  onChangeStatsType: (next) {
                                    setState(() => _statsType = next);
                                    if (!widget.myListViewModel.hasLoadedType(
                                          next,
                                        ) &&
                                        !widget.myListViewModel.isLoading) {
                                      widget.myListViewModel.loadLists(
                                        both: true,
                                      );
                                    }
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
