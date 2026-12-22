import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

class FeedActivityUserHeader extends StatelessWidget {
  const FeedActivityUserHeader({
    super.key,
    required this.user,
    required this.avatarSize,
    required this.avatarRadius,
    required this.onTap,
    this.trailing,
  });

  final SocialUserSummary user;
  final double avatarSize;
  final double avatarRadius;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final userChip = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(avatarRadius),
              border: Border.all(color: AppTheme.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: MediaCover(
              imageUrl: user.avatarUrl,
              width: avatarSize,
              height: avatarSize,
              borderRadius: avatarRadius - 1,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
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
