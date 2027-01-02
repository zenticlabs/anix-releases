import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/utils/post_text.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/options_sheet.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_thread_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/anix_team_answer_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_conversation.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_progress_block.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_reply_tile.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_team_options.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_want_button.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/views/forum_reply_sheet.dart';
import 'package:anix/ui/features/forum/views/widgets/copy_post_text.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_conversation_view.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_reply_bar.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _PostAction { copy, report, block, delete }

/// A thread of AniX's forum: what was asked, how it goes, AniX's answer and
/// the replies. A private one is a conversation instead.
class AniXThreadView extends StatefulWidget {
  const AniXThreadView({super.key, required this.viewModel});

  final AniXThreadViewModel viewModel;

  @override
  State<AniXThreadView> createState() => _AniXThreadViewState();
}

class _AniXThreadViewState extends State<AniXThreadView> {
  static const double _inset = 16;

  AniXThreadViewModel get _vm => widget.viewModel;

  /// The spoilers already shown, by post; 0 is the opening one.
  final Map<int, Set<int>> _revealed = {};

  void _reveal(int post, int spoiler) =>
      setState(() => (_revealed[post] ??= {}).add(spoiler));

  void _openUrl(String url) => unawaited(LinkRoutes.open(context, url));

  /// Whether [action] worked; what went wrong shows here.
  Future<bool> _try(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
      return false;
    }
  }

  void _done(String text) =>
      showAppSnackBar(context, text, type: AppSnackBarType.success);

  bool _isSignedIn() {
    if (_vm.isSignedIn) return true;
    showAppSnackBar(context, context.l10n.aniXSignIn);
    return false;
  }

  Future<void> _tapLight(Future<void> Function() action) async {
    if (_vm.isTeam) {
      showAppSnackBar(context, context.l10n.aniXTeamOnly);
      return;
    }
    if (!_isSignedIn()) return;
    unawaited(HapticFeedback.lightImpact());
    await _try(action);
  }

  Future<void> _reply(AniXThread thread, [AniXPost? to]) async {
    if (_vm.isTeam) return _answer(thread, to);
    if (!_isSignedIn()) return;
    final l10n = context.l10n;
    final text = plainReviewText(to?.blocks ?? thread.blocks);
    final posted = await showForumReplySheet(
      context,
      ForumReply(
        quotedName: to == null
            ? thread.author.name
            : to.isTeam
            ? 'AniX'
            : to.author.name,
        quotedText: text.isEmpty ? thread.title : text,
        draft: _vm.draftFor(to?.id),
        keepDraft: (text) => _vm.keepDraft(to?.id, text),
        preview: (text) async => parsePostText(text),
        ensureTermsAccepted: AppRoutes.ensureAniXTermsAccepted,
        send: (text) => _vm.reply(text, to: to?.id),
        note: l10n.aniXShowsAfterApproval,
        maxLength: AniXDraft.textLimit,
      ),
    );
    if (!posted || !mounted) return;
    showAppSnackBar(
      context,
      l10n.aniXShowsAfterApproval,
      type: AppSnackBarType.success,
      pose: SuriPose.postSent,
    );
  }

  /// Answers as AniX: the thread itself, or one of its replies.
  Future<void> _answer(AniXThread thread, AniXPost? to) async {
    final l10n = context.l10n;
    final sent = await showAniXTeamAnswer(
      context,
      type: thread.type,
      sendLabel: l10n.replySend,
      draft: _vm.draftFor(to?.id),
      keepDraft: (text) => _vm.keepDraft(to?.id, text),
      choices: to == null ? thread.type.choices : const [],
      progress: thread.progress,
      send: (text, progress) => _vm.reply(text, to: to?.id, progress: progress),
    );
    if (sent && mounted) _done(l10n.aniXAnswerSent);
  }

  /// What can be done with the thread, or with one of its replies.
  Future<void> _more(AniXThread thread, [AniXPost? post]) async {
    final isTeams = post?.isTeam ?? false;
    if (_vm.isTeam && !isTeams) {
      return moderateAniXThread(
        context,
        _vm,
        thread,
        post: post,
        onDelete: () => _delete(post),
      );
    }
    final l10n = context.l10n;
    final isMine = (post?.isMine ?? thread.isMine) || _vm.isTeam && isTeams;
    final blocks = post?.blocks ?? thread.blocks;
    final action = await showOptionsSheet<_PostAction>(
      context,
      options: [
        if (hasPostText(blocks))
          (
            value: _PostAction.copy,
            icon: AppIcons.copy,
            label: l10n.copyText,
            hint: '',
          ),
        if (isMine)
          (
            value: _PostAction.delete,
            icon: AppIcons.delete,
            label: l10n.delete,
            hint: l10n.aniXDeleteReplyExplanation,
          )
        else if (!isTeams) ...[
          (
            value: _PostAction.report,
            icon: AppIcons.report,
            label: l10n.report,
            hint: '',
          ),
          (
            value: _PostAction.block,
            icon: AppIcons.block,
            label: l10n.aniXBlock,
            hint: l10n.aniXBlockHint,
          ),
        ],
      ],
    );
    if (!mounted) return;
    switch (action) {
      case _PostAction.copy:
        await copyPostText(context, blocks);
      case _PostAction.report:
        await _report(post);
      case _PostAction.block:
        await _block(post);
      case _PostAction.delete:
        await _delete(post);
      case null:
    }
  }

  Future<void> _report(AniXPost? post) async {
    if (!_isSignedIn()) return;
    final l10n = context.l10n;
    final reason = await showOptionsSheet<AniXReportReason>(
      context,
      title: l10n.aniXReportTitle,
      confirmLabel: l10n.report,
      selected: AniXReportReason.spam,
      options: [
        for (final reason in AniXReportReason.values)
          (value: reason, icon: null, label: reason.label(l10n), hint: ''),
      ],
    );
    if (reason == null || !mounted) return;
    final sent = await _try(() => _vm.report(reason, post: post));
    if (sent && mounted) _done(l10n.aniXReported);
  }

  Future<void> _block(AniXPost? post) async {
    if (!_isSignedIn()) return;
    final blocked = await _try(() => _vm.blockAuthor(post: post));
    if (!blocked || !mounted) return;
    _done(context.l10n.aniXBlockedDone);
    if (post == null) Navigator.of(context).pop();
  }

  Future<void> _delete(AniXPost? post) async {
    final l10n = context.l10n;
    final confirmed = await showAniXNotice(
      context,
      title: l10n.aniXDeleteQuestion,
      message: post == null
          ? l10n.aniXDeleteExplanation
          : l10n.aniXDeleteReplyExplanation,
      actionLabel: l10n.delete,
      canCancel: true,
    );
    if (!confirmed || !mounted) return;
    final deleted = await _try(
      () => post == null ? _vm.deleteThread() : _vm.deletePost(post),
    );
    if (!deleted || !mounted) return;
    _done(l10n.aniXDeleted);
    if (post == null) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final thread = _vm.thread;
      final isPrivate = thread?.isPrivate ?? false;
      return Scaffold(
        backgroundColor: AppTheme.amoledBlack,
        appBar: AppBar(
          backgroundColor: AppTheme.amoledBlack,
          title: Text(
            isPrivate ? thread!.title : l10n.aniXForumTitle,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          actions: [
            if (isPrivate)
              Icon(
                AppIcons.lock,
                size: 20,
                semanticLabel: l10n.aniXPrivateTalk,
              ),
            if (thread != null)
              IconButton(
                onPressed: () => _more(thread),
                icon: const Icon(AppIcons.more),
                tooltip: l10n.aniXMoreOptions,
              ),
          ],
        ),
        bottomNavigationBar: thread == null || isPrivate || !_vm.isWhole
            ? null
            : _bottom(context, thread),
        body: thread == null
            ? _waiting(context)
            : isPrivate
            ? AniXConversation(
                viewModel: _vm,
                thread: thread,
                onOpenUrl: _openUrl,
                onSend: (text) => _try(() => _vm.reply(text)),
              )
            : _page(context, thread),
      );
    },
  );

  Widget? _bottom(BuildContext context, AniXThread thread) {
    if (thread.isOpen) return ForumReplyBar(onTap: () => _reply(thread));
    if (thread.publication != AniXPublication.refused) return null;
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _delete(null),
                child: Text(l10n.delete, textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () => AppRoutes.writeToAniX(
                  context,
                  type: AniXThreadType.other,
                  isPrivate: true,
                ),
                child: Text(l10n.aniXTalk, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Until one opened without its list arrives.
  Widget _waiting(BuildContext context) {
    final error = _vm.error;
    if (error == null) return const Center(child: CircularProgressIndicator());
    return ErrorEmptyState(
      pose: SuriPose.forError(error),
      title: context.l10n.threadLoadError,
      message: context.l10n.errorText(error),
      actionLabel: context.l10n.tryAgain,
      onAction: _vm.load,
    );
  }

  Widget _page(BuildContext context, AniXThread thread) {
    final l10n = context.l10n;
    final error = _vm.error;
    return RefreshIndicator(
      onRefresh: _vm.load,
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 600) {
            unawaited(_vm.loadMore(auto: true));
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(_inset, 8, _inset, 0),
              sliver: SliverList.list(
                children: [
                  Text(
                    thread.title,
                    style: AppTheme.tabTitleStyle.copyWith(height: 1.3),
                  ),
                  const SizedBox(height: 12),
                  AuthorLine(
                    user: thread.author,
                    date: [
                      thread.type.label(l10n),
                      forumDate(l10n, thread.createdAt),
                    ].where((text) => text.isNotEmpty).join(', '),
                  ),
                  const SizedBox(height: 10),
                  for (final block in thread.blocks)
                    ReviewBlockView(
                      block: block,
                      isFirst: block == thread.blocks.first,
                      isLast: block == thread.blocks.last,
                      fontSize: 15,
                      revealed: _revealed[0] ?? const {},
                      onReveal: (spoiler) => _reveal(0, spoiler),
                      onOpenUrl: _openUrl,
                    ),
                  if (thread.type.hasSteps &&
                      thread.publication == AniXPublication.published)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AniXWantButton(
                          thread: thread,
                          onTap: () => _tapLight(_vm.toggleVote),
                        ),
                      ),
                    ),
                  if (_vm.isWhole)
                    AniXProgressBlock(
                      thread: thread,
                      revealed: _revealed,
                      onReveal: _reveal,
                      onOpenUrl: _openUrl,
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: error == null
                          ? const Center(child: CircularProgressIndicator())
                          : InlineErrorBanner(error: error, onRetry: _vm.load),
                    ),
                ],
              ),
            ),
            if (_vm.isWhole && thread.publication == AniXPublication.published)
              _replies(context, thread),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: 28 + MediaQuery.paddingOf(context).bottom,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _replies(BuildContext context, AniXThread thread) {
    final l10n = context.l10n;
    final posts = {for (final post in _vm.replies) post.id: post};
    final rows = aniXReplyRows(_vm.replies);
    final error = _vm.error;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(_inset, 22, _inset, 0),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: rows.isEmpty && !_vm.hasNextPage
                ? Text(
                    l10n.aniXNoReplies,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  )
                : Text(l10n.aniXReplies, style: AppTheme.subSectionTitleStyle),
          ),
          SliverList.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final post = posts[row.comment.id]!;
              final tile = AniXReplyTile(
                row: row,
                post: post,
                revealed: _revealed[post.id] ?? const {},
                onReveal: (spoiler) => _reveal(post.id, spoiler),
                onOpenUrl: _openUrl,
                onLike: () => _tapLight(() => _vm.toggleLike(post)),
                onReply: thread.isOpen ? () => _reply(thread, post) : null,
                onMore: () => _more(thread, post),
              );
              if (row.depth > 0 || index == 0) return tile;
              return Padding(
                padding: const EdgeInsets.only(top: ForumConversationView.gap),
                child: tile,
              );
            },
          ),
          if (_vm.hasNextPage)
            SliverToBoxAdapter(
              child: FeedLoadMoreFooter(
                isLoadingMore: _vm.isLoading,
                error: l10n.errorTextOrNull(error),
                onLoadMore: _vm.loadMore,
              ),
            )
          else if (error != null)
            SliverToBoxAdapter(
              child: InlineErrorBanner(error: error, onRetry: _vm.load),
            ),
        ],
      ),
    );
  }
}
