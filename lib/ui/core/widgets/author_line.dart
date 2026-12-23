import 'package:anix/domain/models/social_user.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Who wrote something and when.
class AuthorLine extends StatelessWidget {
  const AuthorLine({
    super.key,
    required this.user,
    required this.date,
    this.onTap,
    this.trailing,
    this.avatarSize = 34,
  });

  final SocialUserSummary user;

  /// Already written; empty shows none.
  final String date;

  /// Opens their profile.
  final VoidCallback? onTap;
  final Widget? trailing;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: onTap == null ? 0 : 48),
              child: Row(
                children: [
                  ClipOval(
                    child: MediaCover(
                      imageUrl: user.avatarUrl,
                      width: avatarSize,
                      height: avatarSize,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (date.isNotEmpty)
                          Text(
                            date,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (trailing case final trailing?) ...[
          const SizedBox(width: 10),
          trailing,
        ],
      ],
    );
  }
}
