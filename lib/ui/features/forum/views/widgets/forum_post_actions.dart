import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_like_button.dart';
import 'package:flutter/material.dart';

/// What the viewer can do with a post: report it (not their own) and like it.
class ForumPostActions extends StatelessWidget {
  const ForumPostActions({
    super.key,
    required this.isLiked,
    required this.likeCount,
    required this.onLike,
    this.onReport,
    this.reportFirst = false,
  });

  final bool isLiked;
  final int likeCount;
  final VoidCallback onLike;
  final VoidCallback? onReport;

  /// Keeps the heart at the right edge, where the row ends the line.
  final bool reportFirst;

  @override
  Widget build(BuildContext context) {
    final report = onReport == null
        ? null
        : IconButton(
            onPressed: onReport,
            icon: const Icon(AppIcons.report, size: 17),
            color: AppTheme.textMuted,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            tooltip: context.l10n.report,
          );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (reportFirst) ?report,
        ForumLikeButton(
          isLiked: isLiked,
          count: likeCount,
          onTap: onLike,
          alignment: reportFirst
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
        ),
        if (!reportFirst) ?report,
      ],
    );
  }
}
