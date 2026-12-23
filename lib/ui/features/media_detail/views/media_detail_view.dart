import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/switch_fade.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_actions.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_app_bar.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_community.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_quick_increment.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_stats.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_streaming_links.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_synopsis.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tags.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_sticky_tab_bar_delegate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The sections under the title's header.
enum MediaDetailTab { overview, stats, community }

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
    with MediaDetailQuickIncrement {
  late final MediaDetailViewModel _viewModel;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();
  MediaDetailTab _tab = MediaDetailTab.overview;
  static const _tabPadding = EdgeInsets.only(top: 10, bottom: 36);
  bool _isOpeningLink = false;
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
    _viewModel = widget.viewModel..loadDetails();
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
    super.dispose();
  }

  void _openOtherMedia(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openUserProfile(String username) {
    AppRoutes.userProfile(context, username);
  }

  Future<void> _openEditSheet(Media media, MediaListEntry? existing) async {
    if (!widget.authViewModel.session.isAuthenticated) {
      showAppSnackBar(context, context.l10n.signInToEditList);
      return;
    }

    await AppRoutes.editEntry(context, media: media, existingEntry: existing);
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

  double get _tabBarExtent =>
      52 * MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.5);

  /// A short tab still fills the screen under the pinned bar: otherwise the
  /// page scrolls back when it is chosen and the bar leaves the finger.
  Widget _fillingScreen(List<Widget> children) {
    final screen = MediaQuery.sizeOf(context).height;
    final bars =
        MediaQuery.paddingOf(context).top + kToolbarHeight + _tabBarExtent;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(0, screen - bars - _tabPadding.vertical),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  /// Rows that scroll sideways reach the screen's edges; the rest keeps off.
  Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
    child: child,
  );

  void _selectTab(MediaDetailTab tab) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    if (tab == MediaDetailTab.community) unawaited(_viewModel.openCommunity());
    // From deep down, the new tab starts at its top, under the pinned bar.
    final header = _headerKey.currentContext?.size?.height;
    if (header == null || !_scrollController.hasClients) return;
    final pinned = header + MediaDetailAppBar.collapsibleHeight;
    if (_scrollController.offset > pinned) _scrollController.jumpTo(pinned);
  }

  List<Widget> _tabContent(Media media, Color accent) {
    final error = _viewModel.error;
    final waiting = [
      if (error != null)
        ErrorEmptyState(
          pose: SuriPose.forError(error),
          title: context.l10n.detailLoadError,
          message: context.l10n.errorText(error),
          actionLabel: context.l10n.tryAgain,
          onAction: () => _viewModel.loadDetails(forceRefresh: true),
        )
      else if (_viewModel.isLoading && !_viewModel.hasDetails)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
    ];
    return switch (_tab) {
      MediaDetailTab.overview => [
        if (_viewModel.hasDetails || media.cleanDescription.isNotEmpty)
          _inset(
            MediaDetailSynopsis(
              text: media.synopsis(context.l10n),
              accent: accent,
            ),
          ),
        if (media.genres.isNotEmpty || media.tags.isNotEmpty)
          _inset(
            MediaDetailTags(
              genres: media.genres,
              tags: media.tags,
              accent: accent,
              onOpen: (kind, name) => AppRoutes.discoverBrowse(
                context,
                kind: kind,
                type: media.type,
                name: name,
              ),
            ),
          ),
        if (media.streamingLinks.isNotEmpty)
          _inset(
            MediaDetailStreamingLinks(
              media: media,
              onOpenUrl: _openStreamingLink,
            ),
          ),
        ...waiting,
        if (_routeSettled)
          StaggeredEntrance(
            index: 0,
            startedAt: _settledAt,
            child: MediaDetailRelatedContent(
              media: media,
              onOpenMedia: _openOtherMedia,
              onOpenCharacter: (character) => AppRoutes.character(
                context,
                character,
                fromMediaId: media.id,
              ),
              onOpenStaff: (person) =>
                  AppRoutes.staff(context, person, fromMediaId: media.id),
            ),
          ),
      ],
      MediaDetailTab.stats => [
        _fillingScreen([
          ...waiting,
          if (_viewModel.hasDetails) _inset(MediaDetailStats(media: media)),
        ]),
      ],
      MediaDetailTab.community => [
        _fillingScreen([
          ...waiting,
          if (_viewModel.hasDetails)
            MediaDetailCommunity(
              media: media,
              following: _viewModel.followingEntries,
              reviews: _viewModel.reviews,
              accent: accent,
              onOpenUser: _openUserProfile,
              onOpenReview: (review) =>
                  AppRoutes.review(context, review, media),
              onSeeAllReviews: () => AppRoutes.reviews(context, media),
              threads: _viewModel.threads,
              isLoadingThreads: _viewModel.isLoadingThreads,
              threadsError: _viewModel.threadsError,
              onOpenThread: (thread) => AppRoutes.forumThread(context, thread),
              onRetryThreads: _viewModel.loadThreads,
              onSeeAllThreads: _viewModel.hasMoreThreads
                  ? () => AppRoutes.forumThreads(context, media)
                  : null,
            ),
        ]),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        widget.myListViewModel,
        widget.authViewModel,
      ]),
      builder: (context, _) {
        final media = _viewModel.media;
        final session = widget.authViewModel.session;
        final baseAccent = session.accentPreset.primary;
        final parsedCover = DynamicColorUtils.parseHex(media.coverColorHex);
        final dynamicAccent =
            session.useDynamicCoverTheme && parsedCover != null
            ? DynamicColorUtils.vibrantOnDark(parsedCover, fallback: baseAccent)
            : baseAccent;

        final myEntry = widget.myListViewModel.findEntry(media.id);
        final baseTheme = Theme.of(context);
        final detailTheme = baseTheme.copyWith(
          colorScheme: baseTheme.colorScheme.copyWith(
            primary: dynamicAccent,
            onPrimary: DynamicColorUtils.contrastText(dynamicAccent),
          ),
        );

        return Theme(
          data: detailTheme,
          child: Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            body: RefreshIndicator(
              color: dynamicAccent,
              backgroundColor: AppTheme.surfaceCard,
              onRefresh: _viewModel.refresh,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  MediaDetailAppBar(
                    media: media,
                    accent: dynamicAccent,
                    isFavourite: _viewModel.isFavourite,
                    onToggleFavourite: _toggleFavourite,
                    onOpenUrl: _openUrl,
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      key: _headerKey,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          MediaDetailHeader(
                            media: media,
                            accent: dynamicAccent,
                            coverHeroTag: widget.coverHeroTag,
                          ),
                          const SizedBox(height: 16),
                          MediaDetailActions(
                            media: media,
                            entry: myEntry,
                            accent: dynamicAccent,
                            isSignedIn: session.isAuthenticated,
                            canUndo: canUndo,
                            isIncrementing: isQuickIncrementing,
                            onEdit: () => _openEditSheet(media, myEntry),
                            onIncrement: () {
                              if (myEntry != null) quickIncrement(myEntry);
                            },
                            onUndo: handleInlineUndo,
                            onOpenUrl: _openUrl,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: ProfileStickyTabBarDelegate(
                      tabs: [
                        for (final tab in MediaDetailTab.values)
                          switch (tab) {
                            MediaDetailTab.overview => context.l10n.overview,
                            MediaDetailTab.stats => context.l10n.stats,
                            MediaDetailTab.community =>
                              context.l10n.mediaTabCommunity,
                          },
                      ],
                      selectedIndex: _tab.index,
                      onSelect: (index) =>
                          _selectTab(MediaDetailTab.values[index]),
                      extent: _tabBarExtent,
                      fillInset: mediaDetailInset,
                    ),
                  ),
                  SwitchFade(
                    value: _tab,
                    builder: (context, opacity) => SliverFadeTransition(
                      opacity: opacity,
                      // A lazy list: sections below the fold are only built
                      // and laid out when scrolled near.
                      sliver: SliverPadding(
                        padding: _tabPadding,
                        sliver: SliverList.list(
                          key: ValueKey(_tab),
                          children: _tabContent(media, dynamicAccent),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
