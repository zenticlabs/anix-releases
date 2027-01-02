import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

class FeedActivityUserHeader extends StatelessWidget {
  const FeedActivityUserHeader({
    super.key,
    required this.user,
    required this.onTap,
    this.trailing,
  });

  final SocialUserSummary user;
  final VoidCallback? onTap;
  final Widget? trailing;

  static const double _face = 24;

  @override
  Widget build(BuildContext context) {
    final userChip = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MediaCover.avatar(imageUrl: user.avatarUrl, size: _face),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );

    final tappableUser = onTap == null
        ? userChip
        : InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: userChip,
          );

    if (trailing == null) return tappableUser;

    return Row(
      children: [
        Expanded(
          child: Align(alignment: Alignment.centerLeft, child: tappableUser),
        ),
        const SizedBox(width: 6),
        trailing!,
      ],
    );
  }
}
