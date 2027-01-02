import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/pill_tab_bar.dart';
import 'package:anix/ui/core/widgets/pinned_foot_sliver.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_app_bar.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_cast.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_list_edits.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_overview.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_overview_skeleton.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_progress.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_social.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_stats.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tab_page.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The sections under the title's header, side by side.
enum MediaDetailTab { overview, cast, stats, social }

class MediaDetailView extends StatefulWidget {
  const MediaDetailView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    required this.myListViewModel,
    required this.profileViewModel,
    this.coverHeroTag,
  });

  /// Owned by the route (`AppRoutes.mediaDetail`), not disposed here.
  final MediaDetailViewModel viewModel;
  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;
  final ProfileViewModel profileViewModel;

  /// The cover this screen was opened from, which flies into the header.
  final Object? coverHeroTag;

  @override
  State<MediaDetailView> createState() => _MediaDetailViewState();
}

class _MediaDetailViewState extends State<MediaDetailView>
    with SingleTickerProviderStateMixin, MediaDetailListEdits {
  late final MediaDetailViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();
  late final TabController _tabs = TabController(
    length: MediaDetailTab.values.length,
    vsync: this,
  );

  /// The tab most in sight, also halfway through a swipe.
  final ValueNotifier<MediaDetailTab> _tab = ValueNotifier(
    MediaDetailTab.overview,
  );
  bool _isOpeningLink = false;

  /// How solid the bar is: 1 just before the header is all under it.
  final ValueNotifier<double> _barSolidity = ValueNotifier(0);

  @override
  MyListViewModel get myListViewModel => widget.myListViewModel;

  /// The route's open transition, watched until it ends.
  Animation<double>? _routeAnimation;

  /// Whether the open transition is over. The related content (four
  /// horizontal lists of cards) waits for it: building it in the
  /// transition's first frames, when cached details arrive, cost a
  /// ~30 ms frame.
  bool _routeSettled = false;

  /// When [_routeSettled] turned true, so the related content fades in.
  DateTime _settledAt = DateTime(0);

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
    unawaited(_viewModel.loadDetails());
    _tabs.animation!.addListener(_onTabMoved);
    _scrollController.addListener(_followHeader);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _watchRoute();
  }

  void _watchRoute({bool afterFrame = false}) {
    if (!mounted || _routeSettled || _routeAnimation != null) return;
    final route = ModalRoute.of(context);
    // The hero pass builds the route offstage first, where its animation
    // reads as complete: decide once it is on stage. Going on stage does
    // not notify dependents, so check again on the next frame.
    if (route != null && route.offstage) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _watchRoute(afterFrame: true),
      );
      return;
    }
    final animation = route?.animation;
    if (animation == null || animation.isCompleted) {
      // During didChangeDependencies the build that follows shows it.
      if (afterFrame) {
        setState(() => _routeSettled = true);
      } else {
        _routeSettled = true;
      }
      return;
    }
    _routeAnimation = animation..addStatusListener(_onRouteStatus);
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _routeAnimation = null;
    if (!mounted) return;
    setState(() {
      _routeSettled = true;
      _settledAt = DateTime.now();
    });
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _scrollController.dispose();
    _tabs.dispose();
    _tab.dispose();
    _barSolidity.dispose();
    super.dispose();
  }

  void _onTabMoved() {
    final tab = MediaDetailTab.values[_tabs.animation!.value.round()];
    if (tab == _tab.value) return;
    _tab.value = tab;
    if (tab == MediaDetailTab.social) unawaited(_viewModel.openSocial());
  }

  void _selectTab(int index) => _tabs.animateTo(
    index,
    duration: AppMotion.of(context, kTabScrollDuration),
  );

  bool _canEditList() {
    if (widget.authViewModel.session.isAuthenticated) return true;
    showAppSnackBar(context, context.l10n.signInToEditList);
    return false;
  }

  Future<void> _pickStatus(Media media) async {
    if (!_canEditList()) return;
    final status = await AppRoutes.entryStatus(
      context,
      media: media,
      entry: entryOf(media),
    );
    if (mounted && status != null) await setStatus(media, status);
  }

  Future<void> _rate(MediaListEntry entry) async {
    final score = await AppRoutes.entryScore(context, entry);
    if (mounted && score != null) await rateEntry(entry, score);
  }

  void _openUrl(String url) => unawaited(openExternalLink(context, url));

  /// Goes to the service's app when it is installed, else to its site.
  Future<void> _openStreamingLink(String url) async {
    if (_isOpeningLink) return;
    _isOpeningLink = true;
    try {
      final openable = await _viewModel.openableUrl(url);
      if (mounted) await openExternalLink(context, openable);
    } finally {
      _isOpeningLink = false;
    }
  }

  Future<void> _toggleFavourite() async {
    if (!widget.authViewModel.session.isAuthenticated) {
      showAppSnackBar(context, context.l10n.signInToFavorite);
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    // The answer still counts when the screen was closed before it.
    final profileViewModel = widget.profileViewModel;
    try {
      final isFavourite = await _viewModel.toggleFavourite();
      if (isFavourite == null) return;
      profileViewModel.applyFavourite(_viewModel.media, favourite: isFavourite);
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

  /// The pills' row, and what stays on screen of the header: it and the bar.
  double get _tabBarExtent =>
      52 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);
  double get _pinnedExtent =>
      MediaQuery.paddingOf(context).top + kToolbarHeight + _tabBarExtent;

  void _followHeader() {
    // The page itself only scrolls the header away.
    final position = _scrollController.position;
    final left = position.maxScrollExtent - position.pixels;
    _barSolidity.value = ((130 - left) / 70).clamp(0.0, 1.0);
  }

  Widget _header(Media media, Color accent) {
    return RepaintBoundary(
      child: ColoredBox(
        color: AppTheme.amoledBlack,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MediaDetailHeader(
              media: media,
              accent: accent,
              coverHeroTag: widget.coverHeroTag,
              scrollController: _scrollController,
              onOpenUrl: _openUrl,
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
              child: ListenableBuilder(
                listenable: listEdits,
                builder: (context, _) => _progress(media),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: _tabBarExtent,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: mediaDetailInset,
                  vertical: 4,
                ),
                child: ValueListenableBuilder(
                  valueListenable: _tab,
                  builder: (context, tab, _) => PillTabBar(
                    fills: true,
                    tabs: [
                      for (final tab in MediaDetailTab.values)
                        switch (tab) {
                          MediaDetailTab.overview => context.l10n.overview,
                          MediaDetailTab.cast => context.l10n.mediaTabCast,
                          MediaDetailTab.stats => context.l10n.stats,
                          MediaDetailTab.social => context.l10n.mediaTabSocial,
                        },
                    ],
                    selectedIndex: tab.index,
                    onSelect: _selectTab,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progress(Media media) {
    // The page knows its title better than the list, where one just added
    // doesn't say when its next episode airs.
    final entry = entryOf(
      media,
    )?.copyWith(media: _viewModel.hasDetails ? media : null);
    return MediaDetailProgress(
      media: media,
      entry: entry,
      canUndo: canUndo,
      onPickStatus: () => _pickStatus(media),
      onSetStatus: (status) {
        if (_canEditList()) unawaited(setStatus(media, status));
      },
      onRate: () {
        if (entry != null) unawaited(_rate(entry));
      },
      onStep: () {
        if (entry != null) unawaited(stepEntry(entry));
      },
      onUndo: () => undoEdit(media),
    );
  }

  Widget _tabContent(MediaDetailTab tab, Media media, Color accent) {
    final error = _viewModel.error;
    final failed = error == null
        ? null
        : ErrorEmptyState(
            pose: SuriPose.forError(error),
            title: context.l10n.detailLoadError,
            message: context.l10n.errorText(error),
            actionLabel: context.l10n.tryAgain,
            onAction: () => _viewModel.loadDetails(forceRefresh: true),
          );
    if (tab == MediaDetailTab.overview) {
      return MediaDetailOverview(
        viewModel: _viewModel,
        accent: accent,
        onOpenStreamingLink: _openStreamingLink,
        waiting:
            failed ??
            (_viewModel.hasDetails
                ? null
                : const MediaDetailOverviewSkeleton()),
        related: _routeSettled
            ? StaggeredEntrance(
                index: 0,
                startedAt: _settledAt,
                child: MediaDetailRelatedContent(
                  media: media,
                  onOpenMedia: (other) => AppRoutes.mediaDetail(context, other),
                ),
              )
            : null,
      );
    }
    return MediaDetailTabPage(
      children: [
        if (failed != null)
          failed
        else if (!_viewModel.hasDetails)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_viewModel.hasDetails)
          switch (tab) {
            MediaDetailTab.cast => MediaDetailCast(viewModel: _viewModel),
            MediaDetailTab.social => MediaDetailSocial(viewModel: _viewModel),
            _ => Padding(
              padding: const EdgeInsets.fromLTRB(
                mediaDetailInset,
                4,
                mediaDetailInset,
                0,
              ),
              child: MediaDetailStats(media: media),
            ),
          },
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_viewModel, widget.authViewModel]),
      builder: (context, _) {
        final media = _viewModel.media;
        final session = widget.authViewModel.session;
        final parsedCover = DynamicColorUtils.parseHex(media.coverColorHex);
        final dynamicAccent =
            session.useDynamicCoverTheme && parsedCover != null
            ? DynamicColorUtils.vibrantOnDark(parsedCover)
            : AppTheme.accent;
        final baseTheme = Theme.of(context);
        return Theme(
          data: baseTheme.copyWith(
            colorScheme: baseTheme.colorScheme.copyWith(
              primary: dynamicAccent,
              onPrimary: DynamicColorUtils.contrastText(dynamicAccent),
            ),
          ),
          child: Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            body: Stack(
              children: [
                _scrollView(media, dynamicAccent),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: ValueListenableBuilder(
                    valueListenable: _barSolidity,
                    builder: (context, solidity, _) => MediaDetailAppBar(
                      media: media,
                      solidity: solidity,
                      isFavourite: _viewModel.isFavourite,
                      onToggleFavourite: _toggleFavourite,
                      onOpenUrl: _openUrl,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _scrollView(Media media, Color accent) => RefreshIndicator(
    color: accent,
    backgroundColor: AppTheme.surfaceCard,
    edgeOffset: MediaQuery.paddingOf(context).top + kToolbarHeight,
    // The pull starts on the page (0) and goes past the top of a tab's list,
    // inside the side by side tabs (2).
    notificationPredicate: (notification) =>
        notification.depth == (notification is OverscrollNotification ? 2 : 0),
    onRefresh: _viewModel.refresh,
    // The header may grow or shrink with the page still.
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) _followHeader();
        return false;
      },
      child: NestedScrollView(
        controller: _scrollController,
        headerSliverBuilder: (context, _) => [
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: PinnedFootSliver(
              footExtent: _pinnedExtent,
              child: _header(media, accent),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            for (final tab in MediaDetailTab.values)
              _tabContent(tab, media, accent),
          ],
        ),
      ),
    ),
  );
}
