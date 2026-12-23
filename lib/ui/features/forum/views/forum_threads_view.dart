import 'dart:async';

import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/view_models/forum_threads_view_model.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_thread_row.dart';
import 'package:flutter/material.dart';

/// Every discussion of a title on AniList's forum.
class ForumThreadsView extends StatelessWidget {
  const ForumThreadsView({super.key, required this.viewModel});

  final ForumThreadsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          l10n.discussions,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: UnderlineTabs(
                  tabs: [
                    for (final sort in ForumThreadSort.values)
                      UnderlineTab(switch (sort) {
                        ForumThreadSort.recent => l10n.threadSortRecent,
                        ForumThreadSort.mostReplied =>
                          l10n.threadSortMostReplied,
                      }),
                  ],
                  selectedIndex: viewModel.sort.index,
                  onSelect: (index) =>
                      viewModel.setSort(ForumThreadSort.values[index]),
                ),
              ),
              Expanded(child: _list(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final l10n = context.l10n;
    final items = viewModel.items;
    final error = viewModel.error;
    // A page can come empty with more after it: what is hidden left it.
    if (items.isEmpty && !viewModel.hasNextPage) {
      if (error != null) {
        return ErrorEmptyState(
          pose: SuriPose.forError(error),
          title: l10n.threadsLoadError,
          message: l10n.errorText(error),
          actionLabel: l10n.tryAgain,
          onAction: viewModel.load,
        );
      }
      if (viewModel.isLoading) return const RowListSkeleton();
      return ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: l10n.threadsEmptyTitle,
        message: l10n.threadsEmptyMessage,
      );
    }
    return RefreshIndicator(
      onRefresh: () => viewModel.load(forceRefresh: true),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 600) {
            unawaited(viewModel.loadMore(auto: true));
          }
          return false;
        },
        child: ListView.separated(
          key: ValueKey(viewModel.sort),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 28),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) =>
              const Divider(height: 1, color: AppTheme.borderSubtle),
          itemBuilder: (context, index) {
            if (index < items.length) {
              final thread = items[index];
              return ForumThreadRow(
                key: ValueKey(thread.id),
                thread: thread,
                onTap: () => AppRoutes.forumThread(context, thread),
              );
            }
            if (!viewModel.hasNextPage) return const SuriListEnd();
            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: FeedLoadMoreFooter(
                isLoadingMore: viewModel.isLoading,
                error: error == null ? null : l10n.errorText(error),
                onLoadMore: viewModel.loadMore,
              ),
            );
          },
        ),
      ),
    );
  }
}
