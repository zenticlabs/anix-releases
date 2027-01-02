import 'dart:async';

import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/search/search_row.dart';
import 'package:anix/ui/core/tabs/tab_page.dart';
import 'package:anix/ui/core/tabs/tab_search_actions.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_filter_sheet.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_category_tabs.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_conversation_card.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_episodes_row.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_hero.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_home_skeleton.dart';
import 'package:flutter/material.dart';

/// AniList's whole forum: the week's episodes, then the conversations, by
/// category.
class ForumHomeView extends StatefulWidget {
  const ForumHomeView({
    super.key,
    required this.viewModel,
    required this.titles,
    this.pills,
    required this.actions,
    required this.scrollController,
    this.canFollow = false,
  });

  final ForumHomeViewModel viewModel;

  /// The titles of the tab's pages (`TabTitles`).
  final Widget titles;

  /// Changes to AniX's own forum, when there is one.
  final Widget? pills;
  final Widget actions;
  final ScrollController scrollController;

  /// Whether the viewer can follow threads: only who is signed in.
  final bool canFollow;

  @override
  State<ForumHomeView> createState() => _ForumHomeViewState();
}

class _ForumHomeViewState extends State<ForumHomeView> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  bool _isSearchOpen = false;

  static const double _autoLoadExtent = 900;

  ForumHomeViewModel get _vm => widget.viewModel;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  /// Right above the search row, to know how far that is.
  final _aboveSearch = GlobalKey();

  /// Brings what is found right under the search row, not under the picture.
  Future<void> _find(String text) async {
    final loading = _vm.searchFor(text);
    _showResults();
    await loading;
    // Only now it may be long enough to get there.
    _showResults();
  }

  Future<void> _openFilters() async {
    final applied = await showForumFilterSheet(
      context,
      _vm,
      canFollow: widget.canFollow,
    );
    if (applied) _showResults();
  }

  void _showResults() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final edge = _aboveSearch.currentContext;
    if (!mounted || edge == null || !_vm.isFiltered) return;
    // The controller also moves the tab's other pages.
    final position = Scrollable.of(edge).position;
    final below =
        (edge.findRenderObject()! as RenderBox).localToGlobal(Offset.zero).dy -
        MediaQuery.paddingOf(context).top;
    final target = (position.pixels + below).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() < 1) return;
    final duration = AppMotion.of(context, AppMotion.slide);
    if (duration == Duration.zero) return position.jumpTo(target);
    unawaited(
      position.animateTo(
        target,
        duration: duration,
        curve: Curves.easeOutCubic,
      ),
    );
  });

  void _openSearch() {
    setState(() => _isSearchOpen = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    _searchFocus.unfocus();
    _searchController.clear();
    unawaited(_vm.searchFor(''));
    setState(() => _isSearchOpen = false);
  }

  void _open(ForumThread thread) => AppRoutes.forumThread(context, thread);

  bool _onScroll(ScrollUpdateNotification notification) {
    if (notification.depth == 0 &&
        notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < _autoLoadExtent) {
      unawaited(_vm.loadMore(auto: true));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final front = _vm.front;
      final lastReply = forumDate(l10n, front.lastReplyAt);
      final isSearchOpen = _isSearchOpen || _vm.search.isNotEmpty;
      final list = (_vm.sort, _vm.category, _vm.onlyFollowed, _vm.search);
      return NotificationListener<ScrollUpdateNotification>(
        onNotification: _onScroll,
        child: TabPage(
          actions: TabSearchActions(
            trailing: widget.actions,
            isOpen: isSearchOpen,
            tooltip: l10n.forumSearchHint,
            hasFilters: _vm.filterCount > 0,
            onOpen: _openSearch,
            onClose: _closeSearch,
          ),
          controller: widget.scrollController,
          section: (list, _vm.threads.isEmpty, _vm.edition),
          onRefresh: () => _vm.load(forceRefresh: true),
          hero: ForumHero(
            front: front,
            titles: widget.titles,
            line: lastReply.isEmpty ? '' : l10n.forumLastReply(lastReply),
            onShowNews: _vm.hasNews ? _vm.showNews : null,
          ),
          belowHero: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?widget.pills,
              SizedBox(key: _aboveSearch),
            ],
          ),
          tools: !isSearchOpen
              ? null
              : SearchRow(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  hintText: l10n.forumSearchHint,
                  onChanged: (text) {
                    // Emptied by hand is the same as cleared.
                    if (text.trim().isEmpty) unawaited(_vm.searchFor(''));
                  },
                  onSubmitted: _find,
                  onTapOutside: _searchFocus.unfocus,
                  filterCount: _vm.filterCount,
                  onFilters: _openFilters,
                ),
          slivers: _slivers(context),
        ),
      );
    },
  );

  List<Widget> _slivers(BuildContext context) {
    final l10n = context.l10n;
    final threads = _vm.threads;
    final error = _vm.error;
    return [
      if (_vm.onlyFollowed)
        SliverPadding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          sliver: SliverToBoxAdapter(
            child: ActiveFilterRow(
              onClear: _showAll,
              filters: [
                (
                  label: l10n.following,
                  color: Theme.of(context).colorScheme.primary,
                  onRemove: _showAll,
                ),
              ],
            ),
          ),
        ),
      if (error != null && threads.isNotEmpty && !_vm.hasNextPage)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
          sliver: SliverToBoxAdapter(
            child: InlineErrorBanner(
              error: error,
              showsSaved: true,
              onRetry: () => _vm.load(forceRefresh: true),
            ),
          ),
        ),
      // The tabs under it would jump if a category took it away.
      if (_vm.search.isEmpty && !_vm.onlyFollowed)
        if (_vm.front.episodes.isNotEmpty)
          SliverToBoxAdapter(
            child: ForumEpisodesRow(
              threads: _vm.front.episodes,
              onOpen: _open,
              onSeeAll: () => AppRoutes.forumEpisodes(context),
            ),
          )
        else if (threads.isEmpty && error == null && !_vm.isFiltered)
          const SliverToBoxAdapter(child: ForumEpisodesSkeleton()),
      if (threads.isNotEmpty || error == null || _vm.isFiltered) ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 2),
            child: Text(
              _vm.search.isNotEmpty
                  ? l10n.forumResults
                  : _vm.sort == ForumThreadSort.recent
                  ? l10n.forumConversations
                  : _vm.sort.label(l10n),
              style: AppTheme.sectionTitleStyle,
            ),
          ),
        ),
        SliverToBoxAdapter(
          key: const ValueKey('forum_categories'),
          child: ForumCategoryTabs(
            selected: _vm.category,
            onSelect: (category) => _vm.show(
              sort: _vm.sort,
              category: category,
              onlyFollowed: _vm.onlyFollowed,
            ),
          ),
        ),
      ],
      // A page can come empty with more after it: what is hidden left it.
      if (threads.isEmpty && !_vm.hasNextPage)
        SliverToBoxAdapter(child: _withoutThreads(context))
      else ...[
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          sliver: SliverList.separated(
            itemCount: threads.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: ForumConversationCard.gap),
            itemBuilder: (context, index) => ForumConversationCard(
              key: ValueKey(threads[index].id),
              thread: threads[index],
              listed: _vm.category,
              onTap: () => _open(threads[index]),
            ),
          ),
        ),
        if (_vm.hasNextPage)
          SliverPadding(
            padding: const EdgeInsets.only(top: 14),
            sliver: SliverToBoxAdapter(
              child: FeedLoadMoreFooter(
                isLoadingMore: _vm.isLoading,
                error: l10n.errorTextOrNull(error),
                onLoadMore: _vm.loadMore,
              ),
            ),
          )
        else if (!_vm.isLoading && error == null)
          const SliverToBoxAdapter(child: SuriListEnd()),
      ],
    ];
  }

  void _showAll() =>
      unawaited(_vm.show(sort: _vm.sort, category: _vm.category));

  /// Loading, failed, or nothing found.
  Widget _withoutThreads(BuildContext context) {
    final l10n = context.l10n;
    final error = _vm.error;
    if (error != null) {
      return ErrorEmptyState(
        pose: SuriPose.forError(error),
        title: l10n.forumLoadError,
        message: l10n.errorText(error),
        actionLabel: l10n.tryAgain,
        onAction: _vm.load,
      );
    }
    if (_vm.isLoading || !_vm.isFiltered) return const ForumCardsSkeleton();
    if (_vm.onlyFollowed && _vm.category == null && _vm.search.isEmpty) {
      return ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: l10n.forumFollowedEmptyTitle,
        message: l10n.forumFollowedEmptyMessage,
      );
    }
    return ErrorEmptyState(
      pose: SuriPose.searchNoResults,
      title: l10n.forumNoMatchTitle,
      message: l10n.forumNoMatchMessage,
    );
  }
}
