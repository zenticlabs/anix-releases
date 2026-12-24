import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// How many comments a discussion has.
class ForumReplyCount extends StatelessWidget {
  const ForumReplyCount(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      const Icon(AppIcons.comment, size: 14, color: AppTheme.textMuted),
      Text(
        '$count',
        semanticsLabel: context.l10n.commentsCount(count),
        style: const TextStyle(
          fontSize: 12,
          color: AppTheme.textMuted,
          fontFeatures: AppTheme.tabularFigures,
        ),
      ),
    ],
  );
}
