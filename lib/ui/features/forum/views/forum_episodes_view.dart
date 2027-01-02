import 'dart:async';

import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/view_models/forum_threads_view_model.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_episode_card.dart';
import 'package:flutter/material.dart';

/// The discussions of every episode and chapter, as covers.
class ForumEpisodesView extends StatelessWidget {
  const ForumEpisodesView({super.key, required this.viewModel});

  final ForumThreadsViewModel viewModel;

  static const double _inset = 16;
  static const double _gap = 11;
  static const int _columns = 3;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.amoledBlack,
    appBar: AppBar(
      backgroundColor: Colors.transparent,
      titleSpacing: 0,
      title: Text(
        context.l10n.forumCategoryReleases,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    ),
    body: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => _body(context),
      ),
    ),
  );

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final threads = viewModel.items;
    final error = viewModel.error;
    // A page can come empty with more after it: what is hidden left it.
    if (threads.isEmpty && !viewModel.hasNextPage) {
      if (error != null) {
        return ErrorEmptyState(
          pose: SuriPose.forError(error),
          title: l10n.threadsLoadError,
          message: l10n.errorText(error),
          actionLabel: l10n.tryAgain,
          onAction: viewModel.load,
        );
      }
      if (viewModel.isLoading) return const DiscoverGridSkeleton();
      return ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: l10n.forumNoMatchTitle,
        message: l10n.threadsEmptyMessage,
      );
    }
    return RefreshIndicator(
      onRefresh: () => viewModel.load(forceRefresh: true),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 900) {
            unawaited(viewModel.loadMore(auto: true));
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(_inset, 8, _inset, 16),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) => SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _columns,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: _gap,
                    mainAxisExtent: ForumEpisodeCard.heightFor(
                      context,
                      (constraints.crossAxisExtent - _gap * (_columns - 1)) /
                          _columns,
                    ),
                  ),
                  itemCount: threads.length,
                  itemBuilder: (context, index) => ForumEpisodeCard(
                    key: ValueKey(threads[index].id),
                    thread: threads[index],
                    onTap: () => AppRoutes.forumThread(context, threads[index]),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: viewModel.hasNextPage
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: FeedLoadMoreFooter(
                        isLoadingMore: viewModel.isLoading,
                        error: l10n.errorTextOrNull(error),
                        onLoadMore: viewModel.loadMore,
                      ),
                    )
                  : const SuriListEnd(),
            ),
          ],
        ),
      ),
    );
  }
}
