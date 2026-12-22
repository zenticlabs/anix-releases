import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

class FollowingAvatarChip extends StatelessWidget {
  const FollowingAvatarChip({
    super.key,
    required this.user,
    required this.onTap,
  });

  final SocialUserSummary user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipOval(
              child: MediaCover(
                imageUrl: user.avatarUrl,
                width: 54,
                height: 54,
                borderRadius: 27,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
