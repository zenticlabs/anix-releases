import 'dart:async';

import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/search/search_row.dart';
import 'package:anix/ui/core/tabs/tab_page.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_filter_sheet.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_busiest_row.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_hero.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_recent_row.dart';
import 'package:flutter/material.dart';

/// AniList's whole forum: the busiest threads, then all of them.
class ForumHomeView extends StatefulWidget {
  const ForumHomeView({
    super.key,
    required this.viewModel,
    required this.titles,
    this.pills,
    required this.actions,
    required this.scrollController,
  });

  final ForumHomeViewModel viewModel;

  /// The titles of the tab's pages (`TabTitles`).
  final Widget titles;

  /// Changes to AniX's own forum, when there is one.
  final Widget? pills;
  final Widget actions;
  final ScrollController scrollController;

  @override
  State<ForumHomeView> createState() => _ForumHomeViewState();
}

class _ForumHomeViewState extends State<ForumHomeView> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  static const double _autoLoadExtent = 900;

  ForumHomeViewModel get _vm => widget.viewModel;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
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
      final list = (_vm.sort, _vm.category, _vm.search);
      return NotificationListener<ScrollUpdateNotification>(
        onNotification: _onScroll,
        child: TabPage(
          actions: widget.actions,
          controller: widget.scrollController,
          section: (list, _vm.items.isEmpty),
          onRefresh: () => _vm.load(forceRefresh: true),
          hero: ForumHero(
            front: front,
            titles: widget.titles,
            line: lastReply.isEmpty ? '' : l10n.forumLastReply(lastReply),
          ),
          belowHero: widget.pills,
          tools: SearchRow(
            controller: _searchController,
            focusNode: _searchFocus,
            hintText: l10n.forumSearchHint,
            onChanged: (text) {
              // Emptied by hand is the same as cleared.
              if (text.trim().isEmpty) unawaited(_vm.searchFor(''));
            },
            onSubmitted: _vm.searchFor,
            onTapOutside: _searchFocus.unfocus,
            filterCount: _vm.category == null ? 0 : 1,
            onFilters: () => showForumFilterSheet(context, _vm),
          ),
          slivers: _slivers(context),
        ),
      );
    },
  );

  List<Widget> _slivers(BuildContext context) {
    final l10n = context.l10n;
    final items = _vm.items;
    final error = _vm.error;
    final category = _vm.category;
    return [
      if (category != null)
        SliverPadding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          sliver: SliverToBoxAdapter(
            child: ActiveFilterRow(
              onClear: _clearCategory,
              filters: [
                (
                  label: category.label(l10n),
                  color: Theme.of(context).colorScheme.primary,
                  onRemove: _clearCategory,
                ),
              ],
            ),
          ),
        ),
      if (error != null && items.isNotEmpty && !_vm.hasNextPage)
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
      if (!_vm.isFiltered && _vm.front.busiest.isNotEmpty)
        SliverToBoxAdapter(
          child: ForumBusiestRow(threads: _vm.front.busiest, onOpen: _open),
        ),
      // A page can come empty with more after it: what is hidden left it.
      if (items.isEmpty && !_vm.hasNextPage)
        SliverToBoxAdapter(child: _withoutThreads(context))
      else ...[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 2),
            child: Text(
              _vm.sort.label(l10n),
              style: AppTheme.sectionTitleStyle,
            ),
          ),
        ),
        SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: AppTheme.borderSubtle,
          ),
          itemBuilder: (context, index) => ForumRecentRow(
            key: ValueKey(items[index].id),
            thread: items[index],
            onTap: () => _open(items[index]),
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

  void _clearCategory() => unawaited(_vm.show(sort: _vm.sort, category: null));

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
    if (_vm.isLoading || !_vm.isFiltered) return const _RowsSkeleton();
    return ErrorEmptyState(
      pose: SuriPose.searchNoResults,
      title: l10n.forumNoMatchTitle,
      message: l10n.forumNoMatchMessage,
    );
  }
}

/// The rows while they load, with their shape.
class _RowsSkeleton extends StatelessWidget {
  const _RowsSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonScope(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 96, height: 18, borderRadius: 6),
          const SizedBox(height: 14),
          for (var i = 0; i < 6; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  SkeletonBox(width: 38, height: 38, borderRadius: 19),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox(height: 14, borderRadius: 5),
                        SizedBox(height: 8),
                        SkeletonBox(width: 150, height: 11, borderRadius: 5),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
