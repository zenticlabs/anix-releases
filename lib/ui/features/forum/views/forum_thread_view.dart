import 'dart:async';

import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/continue_on_site.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/view_models/forum_thread_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_reply_sheet.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_comment_tile.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_like_button.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_post_actions.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_reply_bar.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A discussion: its opening post, then the comments, to like and answer.
class ForumThreadView extends StatefulWidget {
  const ForumThreadView({super.key, required this.viewModel});

  final ForumThreadViewModel viewModel;

  @override
  State<ForumThreadView> createState() => _ForumThreadViewState();
}

class _ForumThreadViewState extends State<ForumThreadView> {
  /// The spoilers shown of each comment; those of the opening post under 0.
  final Map<int, Set<int>> _revealed = {};

  static const double _inset = 20;

  void _reveal(int commentId, int spoiler) =>
      setState(() => _revealed.putIfAbsent(commentId, () => {}).add(spoiler));

  void _openUrl(String url) => unawaited(LinkRoutes.open(context, url));

  void _openUser(String name) => AppRoutes.userProfile(context, name);

  void _openImage(String url) => AppRoutes.postImage(context, url);

  /// AniList takes reports only on its site: opens [url], the post there.
  void _report(String url) => unawaited(
    continueOnSite(
      context,
      title: context.l10n.reportPostQuestion,
      explanation: context.l10n.reportOnSiteExplanation,
      url: url,
    ),
  );

  Future<void> _like(Future<void> Function() toggle) async {
    if (!widget.viewModel.isSignedIn) {
      showAppSnackBar(context, context.l10n.signInToLike);
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    try {
      await toggle();
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    showAppSnackBar(
      context,
      context.l10n.errorText(error),
      type: AppSnackBarType.error,
    );
  }

  /// Answers the thread, or one of its comments.
  Future<void> _reply([ForumComment? to]) async {
    final l10n = context.l10n;
    if (!widget.viewModel.isSignedIn) {
      showAppSnackBar(context, l10n.signInToReply);
      return;
    }
    final vm = widget.viewModel;
    final text = plainReviewText(to?.blocks ?? vm.thread.blocks);
    final posted = await showForumReplySheet(
      context,
      ForumReply(
        quotedName: (to?.user ?? vm.thread.user).name,
        quotedText: text.isEmpty ? vm.thread.title : text,
        draft: vm.draftFor(to),
        keepDraft: (text) => vm.keepDraft(to, text),
        preview: vm.preview,
        ensureTermsAccepted: AppRoutes.ensureTermsAccepted,
        send: (text) => vm.postReply(text, to: to),
      ),
    );
    if (!posted || !mounted) return;
    showAppSnackBar(
      context,
      l10n.replyPosted,
      type: AppSnackBarType.success,
      pose: SuriPose.postSent,
    );
  }

  Future<void> _delete(ForumComment comment) async {
    final confirmed = await confirmDeleteCommentDialog(context);
    if (!confirmed || !mounted) return;
    try {
      await widget.viewModel.deleteComment(comment);
    } catch (e) {
      _showError(e);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.viewModel,
    builder: (context, _) => _buildScreen(context),
  );

  Widget _buildScreen(BuildContext context) {
    final l10n = context.l10n;
    final thread = widget.viewModel.thread;
    final siteUrl = thread.siteUrl ?? '';
    final hasThread = widget.viewModel.hasThread;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.amoledBlack,
        title: Text(
          l10n.discussion,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (siteUrl.isNotEmpty)
            IconButton(
              onPressed: () => openExternalLink(context, siteUrl),
              icon: const Icon(AppIcons.openExternal),
              tooltip: l10n.openOnAniList,
            ),
        ],
      ),
      bottomNavigationBar: hasThread && !thread.isLocked
          ? ForumReplyBar(onTap: _reply)
          : null,
      body: !hasThread
          ? _waiting(context)
          : RefreshIndicator(
              onRefresh: () => widget.viewModel.load(forceRefresh: true),
              child: NotificationListener<ScrollUpdateNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 600) {
                    unawaited(widget.viewModel.loadMore(auto: true));
                  }
                  return false;
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(_inset, 8, _inset, 10),
                      sliver: SliverList.list(
                        children: [
                          Text(
                            thread.title,
                            style: AppTheme.tabTitleStyle.copyWith(height: 1.3),
                          ),
                          const SizedBox(height: 14),
                          _author(context, thread),
                          if (thread.isLocked) const _LockedLine(),
                        ],
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: _inset),
                      sliver: _post(thread),
                    ),
                    _comments(context),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _author(BuildContext context, ForumThread thread) {
    final l10n = context.l10n;
    final name = thread.user.name;
    return AuthorLine(
      user: thread.user,
      date: [
        ?thread.category?.label(l10n),
        forumDate(l10n, thread.createdAt),
      ].where((text) => text.isNotEmpty).join(', '),
      onTap: name.isEmpty ? null : () => _openUser(name),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.viewModel.isOwn(thread.user))
            ForumReportButton(onPressed: () => _report(thread.address)),
          ForumLikeButton(
            isLiked: thread.isLiked,
            count: thread.likeCount,
            onTap: () => _like(widget.viewModel.toggleThreadLike),
          ),
        ],
      ),
    );
  }

  /// The opening post: a thread opened from the forum's list comes without it.
  Widget _post(ForumThread thread) {
    if (!widget.viewModel.hasPost) {
      final error = widget.viewModel.postError;
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: error == null
              ? const Center(child: CircularProgressIndicator())
              : InlineErrorBanner(
                  error: error,
                  onRetry: widget.viewModel.loadPost,
                ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: thread.blocks.length,
      itemBuilder: (context, index) => ReviewBlockView(
        block: thread.blocks[index],
        revealed: _revealed[0] ?? const {},
        onReveal: (spoiler) => _reveal(0, spoiler),
        onOpenUrl: _openUrl,
        onOpenImage: _openImage,
      ),
    );
  }

  /// Until a thread opened from a link arrives.
  Widget _waiting(BuildContext context) {
    final error = widget.viewModel.postError;
    if (error == null) return const Center(child: CircularProgressIndicator());
    return ErrorEmptyState(
      pose: SuriPose.forError(error),
      title: context.l10n.threadLoadError,
      message: context.l10n.errorText(error),
      actionLabel: context.l10n.tryAgain,
      onAction: widget.viewModel.load,
    );
  }

  Widget _comments(BuildContext context) {
    final l10n = context.l10n;
    final vm = widget.viewModel;
    final error = vm.error;
    final shown = [
      for (final comment in vm.comments) ...ForumCommentRow.of(comment),
    ];
    final Widget? end;
    if (shown.isEmpty && error != null) {
      end = InlineErrorBanner(error: error, onRetry: vm.load);
    } else if (vm.hasNextPage) {
      end = FeedLoadMoreFooter(
        isLoadingMore: vm.isLoading,
        error: error == null ? null : l10n.errorText(error),
        onLoadMore: vm.loadMore,
      );
    } else if (vm.isLoading && shown.isEmpty) {
      end = const Center(child: CircularProgressIndicator());
    } else if (shown.isEmpty) {
      end = Text(
        l10n.repliesEmptyTitle,
        style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
      );
    } else if (vm.showsOneConversation) {
      end = SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: vm.showAllComments,
          child: Text(l10n.seeAllComments),
        ),
      );
    } else {
      end = null;
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        _inset,
        22,
        _inset,
        28 + MediaQuery.paddingOf(context).bottom,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Text(l10n.comments, style: AppTheme.subSectionTitleStyle),
          ),
          SliverList.builder(
            itemCount: shown.length,
            itemBuilder: (context, index) {
              final row = shown[index];
              final comment = row.comment;
              final tile = ForumCommentTile(
                row: row,
                revealed: _revealed[comment.id] ?? const {},
                onReveal: (spoiler) => _reveal(comment.id, spoiler),
                onOpenUrl: _openUrl,
                onOpenUser: _openUser,
                onOpenImage: _openImage,
                onLike: () => _like(() => vm.toggleCommentLike(comment)),
                onReply: vm.isLocked ? null : () => _reply(comment),
                onReport: vm.isOwn(comment.user)
                    ? null
                    : () => _report(vm.thread.commentAddress(comment.id)),
                onDelete: vm.isOwn(comment.user) && !vm.isDeleting(comment)
                    ? () => _delete(comment)
                    : null,
              );
              if (row.depth > 0 || index == 0) return tile;
              return Column(
                children: [
                  const Divider(height: 13, color: AppTheme.borderSubtle),
                  tile,
                ],
              );
            },
          ),
          if (end != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: end,
              ),
            ),
        ],
      ),
    );
  }
}

/// Says why there is no way to answer.
class _LockedLine extends StatelessWidget {
  const _LockedLine();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        const Icon(AppIcons.lock, size: 15, color: AppTheme.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.l10n.threadLocked,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
        ),
      ],
    ),
  );
}
