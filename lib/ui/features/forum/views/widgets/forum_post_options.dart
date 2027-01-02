import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/options_sheet.dart';
import 'package:flutter/material.dart';

/// What can be done with a post besides liking and answering it.
enum ForumPostAction { copy, report, delete }

/// Asks which of [actions] to do with a post; null when dismissed.
Future<ForumPostAction?> showForumPostOptions(
  BuildContext context,
  List<ForumPostAction> actions,
) {
  final l10n = context.l10n;
  return showOptionsSheet(
    context,
    options: [
      for (final action in actions)
        (
          value: action,
          icon: switch (action) {
            ForumPostAction.copy => AppIcons.copy,
            ForumPostAction.report => AppIcons.report,
            ForumPostAction.delete => AppIcons.delete,
          },
          label: switch (action) {
            ForumPostAction.copy => l10n.copyText,
            ForumPostAction.report => l10n.report,
            ForumPostAction.delete => l10n.deleteComment,
          },
          hint: '',
        ),
    ],
  );
}
