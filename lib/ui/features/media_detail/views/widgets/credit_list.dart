import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:flutter/material.dart';

/// The whole list of people in a title or behind it: a page that loads more
/// as it scrolls.
class CreditList<T extends Object> extends StatelessWidget {
  const CreditList({
    super.key,
    required this.title,
    required this.viewModel,
    required this.itemBuilder,
    this.action,
  });

  final String title;
  final PagedViewModel<T> viewModel;
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// At the right of the title.
  final WidgetBuilder? action;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) => Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        actions: [
          if (action case final action?)
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 14),
              child: action(context),
            ),
        ],
      ),
      body: SafeArea(top: false, child: _body(context)),
    ),
  );

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final items = viewModel.items;
    final error = viewModel.error;
    if (items.isEmpty) {
      if (error != null) {
        return ErrorEmptyState(
          pose: SuriPose.forError(error),
          title: l10n.couldNotLoad,
          message: l10n.errorText(error),
          actionLabel: l10n.tryAgain,
          onAction: viewModel.load,
        );
      }
      if (viewModel.isLoading) return const RowListSkeleton();
      return ErrorEmptyState(
        pose: SuriPose.searchNoResults,
        title: l10n.castEmptyTitle,
        message: l10n.castEmptyMessage,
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
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          itemCount: items.length + 1,
          itemBuilder: (context, index) {
            if (index < items.length) return itemBuilder(context, items[index]);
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
