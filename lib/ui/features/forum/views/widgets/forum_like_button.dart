import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_action.dart';
import 'package:flutter/material.dart';

/// The heart of a post, as on the Feed.
class ForumLikeButton extends StatelessWidget {
  const ForumLikeButton({
    super.key,
    required this.isLiked,
    required this.count,
    required this.onTap,
    this.alignment = MainAxisAlignment.center,
  });

  final bool isLiked;
  final int count;
  final VoidCallback onTap;

  /// See [FeedAction.alignment].
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    toggled: isLiked,
    label: context.l10n.like,
    child: FeedAction(
      icon: isLiked ? AppIcons.heart : AppIcons.heartOutline,
      count: count,
      color: isLiked
          ? Theme.of(context).colorScheme.error
          : AppTheme.textSecondary,
      onTap: onTap,
      alignment: alignment,
    ),
  );
}
