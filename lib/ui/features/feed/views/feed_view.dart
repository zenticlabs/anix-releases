import 'dart:async';

import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activities_header.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_list.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_following_section.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_notifications_button.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_page.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_selection_bar.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_skeleton.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_status_composer.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FeedView extends StatefulWidget {
  const FeedView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    required this.profileViewModel,
    this.notificationsViewModel,
    this.scrollController,
    this.titles,
  });

  final FeedViewModel viewModel;
  final AuthViewModel authViewModel;
  final ProfileViewModel profileViewModel;
  final NotificationsViewModel? notificationsViewModel;

  /// The shell's, to bring the tab back to its top; null: its own.
  final ScrollController? scrollController;

  /// The titles of the tab's pages, in place of the Feed's alone.
  final Widget? titles;

  @override
  State<FeedView> createState() => _FeedViewState();
}

class _FeedViewState extends State<FeedView> with WidgetsBindingObserver {
  final TextEditingController _statusController = TextEditingController();
  late final ScrollController _scrollController =
      widget.scrollController ?? ScrollController();
  final FocusNode _statusFocusNode = FocusNode();
  final GlobalKey _composerKey = GlobalKey();
  bool _composerExpanded = false;

  /// Distance to the end of the list at which the next page loads.
  static const double _autoLoadExtent = 900;

  /// One page per drag: grouped activities can add little height.
  bool _autoLoadedThisDrag = false;

  bool _pendingScrollToComposer = false;
  Timer? _composerScrollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _composerScrollTimer?.cancel();
    _statusController.dispose();
    if (widget.scrollController == null) _scrollController.dispose();
    _statusFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) return;
    if (_composerExpanded && _pendingScrollToComposer) {
      final bottomInset = View.of(context).viewInsets.bottom;
      if (bottomInset > 0) {
        _composerScrollTimer?.cancel();
        _composerScrollTimer = Timer(
          const Duration(milliseconds: 110),
          _runPendingComposerScroll,
        );
      }
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _autoLoadedThisDrag = false;
    } else if (!_autoLoadedThisDrag &&
        (notification is ScrollUpdateNotification ||
            notification is OverscrollNotification) &&
        notification.metrics.extentAfter < _autoLoadExtent) {
      _autoLoadedThisDrag = widget.viewModel.autoLoadMore();
    }
    return false;
  }

  void _runPendingComposerScroll() {
    _composerScrollTimer?.cancel();
    _pendingScrollToComposer = false;
    _scrollComposerIntoView();
  }

  void _scrollComposerIntoView() {
    if (!mounted || !_composerExpanded) return;
    final ctx = _composerKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.15,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _toggleComposer() {
    HapticFeedback.selectionClick();
    final expanding = !_composerExpanded;
    setState(() => _composerExpanded = expanding);
    if (expanding) {
      _pendingScrollToComposer = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_composerExpanded) return;
        _statusFocusNode.requestFocus();
      });
      _composerScrollTimer?.cancel();
      _composerScrollTimer = Timer(
        const Duration(milliseconds: 380),
        _runPendingComposerScroll,
      );
    } else {
      _composerScrollTimer?.cancel();
      _pendingScrollToComposer = false;
      FocusScope.of(context).unfocus();
    }
  }

  void _closeComposer() {
    _composerScrollTimer?.cancel();
    _pendingScrollToComposer = false;
    FocusScope.of(context).unfocus();
    setState(() => _composerExpanded = false);
  }

  void _openNotifications() {
    final notificationsVm = widget.notificationsViewModel;
    if (notificationsVm == null) return;
    AppRoutes.notifications(context);
  }

  Future<void> _submitStatus() async {
    final text = _statusController.text.trim();
    if (text.isEmpty || widget.viewModel.isPostingStatus) return;
    FocusScope.of(context).unfocus();
    if (!await AppRoutes.ensureTermsAccepted(context) || !mounted) return;
    try {
      await widget.viewModel.postTextStatus(text);
      if (!mounted) return;
      _statusController.clear();
      setState(() => _composerExpanded = false);
      showAppSnackBar(
        context,
        context.l10n.feedStatusPosted,
        type: AppSnackBarType.success,
        pose: SuriPose.postSent,
      );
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

  void _openDetails(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openUserProfile(String username) {
    final cleaned = username.trim().replaceFirst(RegExp(r'^@+'), '');
    if (cleaned.isEmpty) return;
    AppRoutes.userProfile(context, cleaned);
  }

  void _findPeople() => _showFriends(startsAtDiscover: true);

  /// Following people there reloads the Feed only once, after the sheet.
  Future<void> _showFriends({bool startsAtDiscover = false}) async {
    final vm = widget.viewModel..feedHidden();
    await AppRoutes.friends(context, startsAtDiscover: startsAtDiscover);
    if (!mounted) return;
    vm.feedShown();
    unawaited(vm.loadFeed());
    unawaited(vm.refreshLatestIfStale());
  }

  Future<void> _deleteSelectedActivities() async {
    final vm = widget.viewModel;
    if (!vm.hasSelection || vm.isDeletingSelected) return;
    final targets = vm.selectedOwnActivities;
    if (targets.isEmpty) {
      vm.clearSelection();
      return;
    }

    final confirmed = await confirmDeleteActivityDialog(
      context,
      count: targets.length,
    );
    if (!confirmed || !mounted) return;

    final deleted = await vm.deleteSelected(targets);
    final failedCount = targets.length - deleted.length;
    if (!mounted || failedCount == 0) return;
    showAppSnackBar(
      context,
      failedCount == 1
          ? context.l10n.deleteOneActivityFailed
          : context.l10n.deleteActivitiesFailed(failedCount),
      type: AppSnackBarType.error,
    );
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

  List<Widget> _slivers(FeedViewModel vm, DateTime now) {
    return [
      if (vm.error != null)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          sliver: SliverToBoxAdapter(
            child: InlineErrorBanner(
              error: vm.error!,
              showsSaved: true,
              onRetry: () => vm.loadFeed(force: true),
            ),
          ),
        ),
      FeedFollowingSection(
        hasFriends: vm.followingUsers.isNotEmpty,
        watchingGroups: vm.audience.friend == null
            ? vm.watchingGroups
            : const [],
        viewerAvatarUrl: widget.profileViewModel.profile?.avatarUrl,
        onAddUser: _findPeople,
        onOpenMedia: _openDetails,
        watchingOrder: vm.watchingOrder,
      ),
      SliverToBoxAdapter(
        child: FeedActivitiesHeader(
          composerExpanded: _composerExpanded,
          onToggleComposer: _toggleComposer,
        ),
      ),
      SliverToBoxAdapter(
        child: AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: _composerExpanded
              ? Padding(
                  key: _composerKey,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: FeedStatusComposer(
                    controller: _statusController,
                    focusNode: _statusFocusNode,
                    isPosting: vm.isPostingStatus,
                    onCancel: _closeComposer,
                    onSubmit: _submitStatus,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
      if (vm.activities.isEmpty && (vm.isLoadingMore || vm.isLoading))
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
        )
      else if (vm.activities.isEmpty && vm.loadMoreError == null)
        SliverToBoxAdapter(
          child: ErrorEmptyState(
            pose: SuriPose.searchNoResults,
            title: context.l10n.feedEmptyTitle,
            message: context.l10n.feedEmptyMessage,
          ),
        )
      else ...[
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: FeedActivityList(
            viewModel: vm,
            now: now,
            selectionMode: vm.hasSelection,
            onOpenUser: _openUserProfile,
            onOpenMedia: _openDetails,
            onOpenReplies: _openActivityReplies,
          ),
        ),
        if (vm.hasNextPage)
          SliverToBoxAdapter(
            child: FeedLoadMoreFooter(
              isLoadingMore: vm.isLoadingMore,
              error: context.l10n.errorTextOrNull(vm.loadMoreError),
              onLoadMore: vm.loadMoreActivities,
            ),
          )
        else
          const SliverToBoxAdapter(child: SuriListEnd()),
      ],
      SliverToBoxAdapter(child: SizedBox(height: _composerExpanded ? 260 : 16)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.viewModel,
        widget.authViewModel,
        widget.profileViewModel,
        if (widget.notificationsViewModel != null)
          widget.notificationsViewModel!,
      ]),
      builder: (context, _) {
        final session = widget.authViewModel.session;
        final vm = widget.viewModel;

        if (!session.isAuthenticated) {
          return Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            body: SafeArea(
              child: Column(
                children: [
                  AppTabHeader(
                    title: context.l10n.feedTitle,
                    titles: widget.titles,
                  ),
                  Expanded(
                    child: ErrorEmptyState(
                      pose: SuriPose.socialHeart,
                      title: context.l10n.feedGuestTitle,
                      message: context.l10n.feedGuestMessage,
                      actionLabel: context.l10n.signInWithAniList,
                      actionIcon: AppIcons.login,
                      onAction: widget.authViewModel.launchAniListOAuth,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final inSelectionMode = vm.hasSelection;
        final selectionBar = FeedSelectionBar(
          count: vm.selectedIds.length,
          isDeleting: vm.isDeletingSelected,
          onCancel: vm.clearSelection,
          onDelete: _deleteSelectedActivities,
        );
        final bell = widget.notificationsViewModel == null
            ? null
            : FeedNotificationsButton(
                unreadCount: widget.notificationsViewModel!.unreadCount,
                onPressed: _openNotifications,
              );
        final hasContent =
            vm.activities.isNotEmpty || vm.followingUsers.isNotEmpty;

        return PopScope(
          canPop: !inSelectionMode,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) vm.clearSelection();
          },
          child: hasContent
              ? NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: FeedPage(
                    viewModel: vm,
                    viewerAvatarUrl: widget.profileViewModel.profile?.avatarUrl,
                    titles: widget.titles,
                    actions: bell,
                    selectionBar: inSelectionMode ? selectionBar : null,
                    slivers: _slivers(vm, DateTime.now()),
                    controller: _scrollController,
                    onOpenFriends: _showFriends,
                    onFindPeople: _findPeople,
                    onOpenUser: _openUserProfile,
                  ),
                )
              : Scaffold(
                  backgroundColor: AppTheme.amoledBlack,
                  body: SafeArea(
                    child: Column(
                      children: [
                        AppTabHeader(
                          title: context.l10n.feedTitle,
                          titles: widget.titles,
                          trailing: bell,
                        ),
                        Expanded(child: _withoutContent(vm)),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  /// Loading, failed, or an account with nothing to show yet.
  Widget _withoutContent(FeedViewModel vm) {
    if (vm.isLoading) return const FeedSkeleton();
    if (vm.error != null) {
      return ErrorEmptyState(
        pose: SuriPose.forError(vm.error!),
        title: context.l10n.feedLoadError,
        message: context.l10n.errorText(vm.error!),
        actionLabel: context.l10n.tryAgain,
        onAction: () => vm.loadFeed(force: true),
      );
    }
    return RefreshIndicator(
      onRefresh: () => vm.loadFeed(force: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: CustomScrollView(
          controller: _scrollController,
          slivers: _slivers(vm, DateTime.now()),
        ),
      ),
    );
  }
}
