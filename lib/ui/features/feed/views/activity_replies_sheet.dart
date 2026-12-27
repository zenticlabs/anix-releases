import 'dart:async';

import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/feed/view_models/activity_replies_view_model.dart';
import 'package:anix/ui/features/feed/views/widgets/activity_context_header.dart';
import 'package:anix/ui/features/feed/views/widgets/activity_reply_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// "3d ago" while recent, then the date.
String formatActivityRelativeTime(
  AppLocalizations l10n,
  DateTime date, [
  DateTime? reference,
]) {
  final now = reference ?? DateTime.now();
  final diff = now.difference(date);
  if (diff.inSeconds < 60) return l10n.timeAgoNow;
  if (diff.inMinutes < 60) return l10n.timeAgoMinutes(diff.inMinutes);
  if (diff.inHours < 24) return l10n.timeAgoHours(diff.inHours);
  if (diff.inDays < 30) return l10n.timeAgoDays(diff.inDays);
  return DateFormat.yMMMd(l10n.localeName).format(date);
}

Future<bool> confirmDeleteActivityDialog(
  BuildContext context, {
  int count = 1,
}) async {
  final isPlural = count > 1;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        isPlural
            ? context.l10n.deleteActivitiesQuestion(count)
            : context.l10n.deleteActivityQuestion,
      ),
      content: Text(
        isPlural
            ? context.l10n.deleteActivitiesExplanation
            : context.l10n.deleteActivityExplanation,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            context.l10n.delete,
            style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}

Future<bool> confirmDeleteCommentDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.l10n.deleteCommentQuestion),
      content: Text(context.l10n.deleteCommentExplanation),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            context.l10n.delete,
            style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}

class ActivityRepliesSheet extends StatefulWidget {
  const ActivityRepliesSheet({
    super.key,
    required this.viewModel,
    this.canDelete = false,
    this.onSelectUser,
    this.onSelectMedia,
  });

  /// Owned by `AppRoutes.activityReplies`, not disposed here.
  final ActivityRepliesViewModel viewModel;

  /// Whether the viewer can delete their own activity from here.
  final bool canDelete;

  final ValueChanged<String>? onSelectUser;
  final ValueChanged<Media>? onSelectMedia;

  @override
  State<ActivityRepliesSheet> createState() => _ActivityRepliesSheetState();
}

class _ActivityRepliesSheetState extends State<ActivityRepliesSheet> {
  final TextEditingController _composerController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  ActivityRepliesViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.start();
  }

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submitReply() async {
    if (!_vm.isAuthenticated || _vm.isSending) return;
    final text = _composerController.text.trim();
    if (text.isEmpty) return;
    if (!await AppRoutes.ensureTermsAccepted(context) || !mounted) return;

    unawaited(HapticFeedback.lightImpact());
    final posted = await _vm.submitReply(text);
    if (!posted || !mounted) return;
    _composerController.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _toggleActivityLike() async {
    if (!_vm.isAuthenticated) return;
    unawaited(HapticFeedback.lightImpact());
    await _vm.toggleActivityLike();
  }

  Future<void> _toggleSubscription() async {
    unawaited(HapticFeedback.lightImpact());
    await _vm.toggleSubscription();
  }

  Future<void> _toggleReplyLike(ActivityReplyItem reply) async {
    if (!_vm.isAuthenticated) return;
    unawaited(HapticFeedback.lightImpact());
    await _vm.toggleReplyLike(reply);
  }

  Future<void> _confirmDeleteReply(ActivityReplyItem reply) async {
    final confirmed = await confirmDeleteCommentDialog(context);
    if (!confirmed || !mounted) return;
    await _vm.deleteReply(reply);
  }

  Future<void> _confirmAndDeleteActivity() async {
    if (!_vm.isAuthenticated || _vm.isDeletingActivity) return;
    final confirmed = await confirmDeleteActivityDialog(context);
    if (!confirmed || !mounted) return;
    final deleted = await _vm.deleteActivity();
    if (!deleted || !mounted) return;
    Navigator.of(context).pop();
  }

  void _handleUserTap(String username) {
    final callback = widget.onSelectUser;
    if (callback == null) return;
    Navigator.of(context).pop();
    callback(username);
  }

  void _handleMediaTap(Media media) {
    final callback = widget.onSelectMedia;
    if (callback == null) return;
    Navigator.of(context).pop();
    callback(media);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.86;
    final now = DateTime.now();

    return AnimatedPadding(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const SheetDragHandle(),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ActivityContextHeader(
                activity: _vm.activity,
                relativeTime: formatActivityRelativeTime(
                  context.l10n,
                  _vm.activity.createdDate,
                  now,
                ),
                onTapUser: widget.onSelectUser != null
                    ? () => _handleUserTap(_vm.activity.user.name)
                    : null,
                onTapMedia:
                    _vm.activity.media != null && widget.onSelectMedia != null
                    ? () => _handleMediaTap(_vm.activity.media!)
                    : null,
                onToggleLike: _vm.isAuthenticated ? _toggleActivityLike : null,
                onToggleSubscribe: _vm.isAuthenticated && !_vm.isOwnActivity
                    ? _toggleSubscription
                    : null,
                onDelete: widget.canDelete && _vm.isOwnActivity
                    ? _confirmAndDeleteActivity
                    : null,
                isDeleting: _vm.isDeletingActivity,
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            Flexible(child: _buildBody(scheme, now)),
            if (_vm.actionError != null)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: scheme.error.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.errorText(_vm.actionError!),
                        style: TextStyle(fontSize: 12, color: scheme.error),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _vm.clearActionError(),
                      icon: Icon(AppIcons.close, size: 16, color: scheme.error),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            const Divider(height: 1),
            _buildComposer(scheme, _vm.isAuthenticated),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ColorScheme scheme, DateTime now) {
    if (_vm.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 42),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_vm.error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.offline, size: 32, color: scheme.error),
            const SizedBox(height: 10),
            Text(
              context.l10n.errorText(_vm.error!),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () => _vm.loadReplies(forceRefresh: true),
              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      );
    }

    if (_vm.replies.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.comment, size: 34, color: AppTheme.textMuted),
            SizedBox(height: 10),
            Text(
              context.l10n.repliesEmptyTitle,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              context.l10n.repliesEmptyMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: _vm.replies.length + (_vm.hasNextPage ? 1 : 0),
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (index == _vm.replies.length) {
          return Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Center(
              child: TextButton(
                onPressed: _vm.isLoadingMore ? null : _vm.loadMoreReplies,
                child: _vm.isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.loadMoreComments),
              ),
            ),
          );
        }

        final reply = _vm.replies[index];
        return ActivityReplyTile(
          key: ValueKey('reply_${reply.id}'),
          reply: reply,
          relativeTime: formatActivityRelativeTime(
            context.l10n,
            reply.createdDate,
            now,
          ),
          isOwn: _vm.isOwnReply(reply),
          isDeleting: _vm.isDeletingReply(reply.id),
          onTapUser: widget.onSelectUser != null
              ? () => _handleUserTap(reply.user.name)
              : null,
          onToggleLike: _vm.isAuthenticated
              ? () => _toggleReplyLike(reply)
              : null,
          onDelete: () => _confirmDeleteReply(reply),
        );
      },
    );
  }

  Widget _buildComposer(ColorScheme scheme, bool isAuthenticated) {
    if (!isAuthenticated) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Text(
          context.l10n.repliesSignInPrompt,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _composerController,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _submitReply(),
              decoration: InputDecoration(
                hintText: context.l10n.replyHint,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: AppTheme.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: AppTheme.borderSubtle),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(color: scheme.primary, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _composerController,
            builder: (context, value, _) {
              final canSend = value.text.trim().isNotEmpty && !_vm.isSending;
              return IconButton.filled(
                onPressed: canSend ? _submitReply : null,
                tooltip: context.l10n.sendComment,
                style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
                icon: _vm.isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(AppIcons.send, size: 20),
              );
            },
          ),
        ],
      ),
    );
  }
}
