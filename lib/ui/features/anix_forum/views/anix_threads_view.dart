import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_threads_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_answered_card.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_thread_row.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_vote_box.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_write_button.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Every public thread of one type: suggestions to vote on, problems by
/// state, questions and criticism with what AniX answered.
class AniXThreadsView extends StatefulWidget {
  const AniXThreadsView({
    super.key,
    required this.viewModel,
    required this.forumViewModel,
  });

  final AniXThreadsViewModel viewModel;
  final AniXForumViewModel forumViewModel;

  @override
  State<AniXThreadsView> createState() => _AniXThreadsViewState();
}

class _AniXThreadsViewState extends State<AniXThreadsView> {
  AniXThreadsViewModel get _vm => widget.viewModel;

  void _write() => unawaited(AppRoutes.writeToAniX(context, type: _vm.type));

  void _open(AniXThread thread) =>
      unawaited(AppRoutes.aniXThread(context, thread.id, thread: thread));

  /// Whoever speaks for AniX writes nothing as a person.
  bool get _isTeam => widget.forumViewModel.isTeam;

  Future<void> _vote(AniXThread thread) async {
    if (_isTeam) {
      showAppSnackBar(context, context.l10n.aniXTeamOnly);
      return;
    }
    if (!widget.forumViewModel.isSignedIn) {
      showAppSnackBar(context, context.l10n.aniXSignIn);
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    try {
      await _vm.toggleVote(thread);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.amoledBlack,
        title: Text(
          _vm.type.pluralLabel(l10n),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListenableBuilder(
        listenable: _vm,
        builder: (context, _) => RefreshIndicator(
          onRefresh: () => _vm.load(forceRefresh: true),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (notification) {
              if (notification.metrics.extentAfter < 600) {
                unawaited(_vm.loadMore(auto: true));
              }
              return false;
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: _slivers(context),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _slivers(BuildContext context) {
    final l10n = context.l10n;
    final items = _vm.items;
    final error = _vm.error;
    if (items.isEmpty && !_vm.hasNextPage) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: error != null
              ? ErrorEmptyState(
                  pose: SuriPose.forError(error),
                  title: l10n.forumLoadError,
                  message: l10n.errorText(error),
                  actionLabel: l10n.tryAgain,
                  onAction: _vm.load,
                )
              : _vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ErrorEmptyState(
                  pose: SuriPose.searchNoResults,
                  title: l10n.aniXEmptyTitle,
                  message: _isTeam ? l10n.aniXEmptyTeam : l10n.aniXEmptyMessage,
                  actionLabel: _isTeam ? null : _vm.type.verb(l10n),
                  actionIcon: AppIcons.edit,
                  onAction: _isTeam ? null : _write,
                ),
        ),
      ];
    }
    final hasCards = !_vm.type.hasSteps;
    return [
      SliverToBoxAdapter(
        child: AniXWriteLine(
          text: _vm.type == AniXThreadType.suggestion
              ? l10n.aniXMostVotedFirst
              : l10n.aniXNewestFirst,
          label: _vm.type.verb(l10n),
          onWrite: _isTeam ? null : _write,
        ),
      ),
      SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => hasCards
            ? const SizedBox(height: 10)
            : const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: AppTheme.borderSubtle,
              ),
        itemBuilder: (context, index) => _item(context, items[index]),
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
        ),
      SliverPadding(
        padding: EdgeInsets.only(
          bottom: 28 + MediaQuery.paddingOf(context).bottom,
        ),
      ),
    ];
  }

  Widget _item(BuildContext context, AniXThread thread) => switch (_vm.type) {
    AniXThreadType.suggestion => AniXThreadRow(
      key: ValueKey(thread.id),
      thread: thread,
      onTap: () => _open(thread),
      leading: AniXVoteBox(thread: thread, onTap: () => _vote(thread)),
    ),
    AniXThreadType.problem => AniXThreadRow(
      key: ValueKey(thread.id),
      thread: thread,
      detail: context.l10n.aniXPeopleToo(thread.votes),
      onTap: () => _open(thread),
    ),
    _ => Padding(
      key: ValueKey(thread.id),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AniXAnsweredCard(thread: thread, onTap: () => _open(thread)),
    ),
  };
}
