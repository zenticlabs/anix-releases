import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_sheet.dart';
import 'package:flutter/material.dart';

/// Asks before [ban], which answers what [unban] needs to undo it, and says
/// how it went; whether the person was banned.
Future<bool> banFromAniX(
  BuildContext context, {
  required Future<int> Function() ban,
  required Future<void> Function(int person) unban,
}) async {
  final l10n = context.l10n;
  final confirmed = await showAniXNotice(
    context,
    title: l10n.aniXBanQuestion,
    message: l10n.aniXBanExplanation,
    actionLabel: l10n.aniXBan,
    canCancel: true,
  );
  if (!confirmed || !context.mounted) return false;
  // The screen may be gone by the time it is undone.
  final overlay = Overlay.of(context, rootOverlay: true).context;
  void failed(Object error) {
    if (!overlay.mounted) return;
    showAppSnackBar(
      overlay,
      l10n.errorText(error),
      type: AppSnackBarType.error,
    );
  }

  try {
    final person = await ban();
    if (!overlay.mounted) return true;
    showAppSnackBar(
      overlay,
      l10n.aniXBanned,
      type: AppSnackBarType.success,
      actionLabel: l10n.undo,
      onAction: () => unawaited(unban(person).catchError(failed)),
    );
    return true;
  } catch (e) {
    failed(e);
    return false;
  }
}
