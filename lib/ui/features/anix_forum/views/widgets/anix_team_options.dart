import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_thread_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_ban.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_options_sheet.dart';
import 'package:flutter/material.dart';

/// What AniX does with someone's [thread], or with one of its replies
/// ([post]): asks which, does it and says how it went.
Future<void> moderateAniXThread(
  BuildContext context,
  AniXThreadViewModel viewModel,
  AniXThread thread, {
  AniXPost? post,
  required Future<void> Function() onDelete,
}) async {
  final l10n = context.l10n;
  Future<void> change(Future<void> Function() action) async {
    Object? error;
    try {
      await action();
    } catch (e) {
      error = e;
    }
    if (!context.mounted) return;
    showAppSnackBar(
      context,
      error == null ? l10n.aniXSaved : l10n.errorText(error),
      type: error == null ? AppSnackBarType.success : AppSnackBarType.error,
    );
  }

  final action = await _showOptions(context, thread, post: post);
  if (!context.mounted) return;
  switch (action) {
    case _TeamAction.progress:
      final progress = await showAniXOptions<AniXProgress>(
        context,
        title: l10n.aniXProgress,
        selected: thread.progress,
        options: [
          for (final step in thread.type.choices)
            (
              value: step,
              icon: null,
              label: step.label(l10n, thread.type),
              hint: '',
            ),
        ],
      );
      if (progress == null || progress == thread.progress) return;
      await change(() => viewModel.setProgress(progress));
    case _TeamAction.lock || _TeamAction.unlock:
      await change(
        () => viewModel.setLocked(isLocked: action == _TeamAction.lock),
      );
    case _TeamAction.delete:
      await onDelete();
    case _TeamAction.ban:
      final banned = await banFromAniX(
        context,
        ban: () => viewModel.ban(post: post),
        unban: viewModel.unban,
      );
      // The thread went with who wrote it.
      if (banned && post == null && context.mounted) {
        Navigator.of(context).pop();
      }
    case null:
  }
}

enum _TeamAction { progress, lock, unlock, delete, ban }

Future<_TeamAction?> _showOptions(
  BuildContext context,
  AniXThread thread, {
  AniXPost? post,
}) {
  final l10n = context.l10n;
  final isPublished = thread.publication == AniXPublication.published;
  return showAniXOptions<_TeamAction>(
    context,
    options: [
      if (post == null && isPublished) ...[
        if (thread.type.hasSteps)
          (
            value: _TeamAction.progress,
            icon: AppIcons.edit,
            label: l10n.aniXChangeProgress,
            hint: thread.stateLabel(l10n),
          ),
        (
          value: thread.isLocked ? _TeamAction.unlock : _TeamAction.lock,
          icon: AppIcons.lock,
          label: thread.isLocked ? l10n.aniXUnlock : l10n.aniXLock,
          hint: '',
        ),
      ],
      (
        value: _TeamAction.delete,
        icon: AppIcons.delete,
        label: l10n.delete,
        hint: l10n.aniXDeleteReplyExplanation,
      ),
      (
        value: _TeamAction.ban,
        icon: AppIcons.block,
        label: l10n.aniXDeleteAndBan,
        hint: '',
      ),
    ],
  );
}
