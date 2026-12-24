import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_part.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

class ProfileIdentityBlock extends StatelessWidget {
  const ProfileIdentityBlock({
    super.key,
    required this.data,
    required this.isOwnProfile,
    required this.aboutExpanded,
    required this.onToggleAbout,
    required this.onTapFollowers,
    required this.onTapFollowing,
    this.isTogglingFollow = false,
    this.onToggleFollow,
    this.onTapCompare,
    this.onTapAvatar,
    this.centered = false,
  });

  final FullUserProfileData data;
  final bool isOwnProfile;
  final bool aboutExpanded;
  final VoidCallback onToggleAbout;
  final VoidCallback onTapFollowers;
  final VoidCallback onTapFollowing;
  final bool isTogglingFollow;
  final VoidCallback? onToggleFollow;
  final VoidCallback? onTapCompare;

  /// Makes the avatar a button with an edit badge (own profile only).
  final VoidCallback? onTapAvatar;

  /// Avatar above a centered name (the profile tab's hero header).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final profile = data.profile;
    final hasBadges =
        (!isOwnProfile && (data.isFollower || data.isBlocked)) ||
        (data.donatorBadge != null && data.donatorBadge!.trim().isNotEmpty) ||
        data.createdDate != null;
    final avatarSize = centered ? 92.0 : 68.0;
    final Widget avatarImage = Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.amoledBlack,
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: ClipOval(
        child: MediaCover(
          imageUrl: profile.avatarUrl,
          width: avatarSize,
          height: avatarSize,
          borderRadius: avatarSize / 2,
        ),
      ),
    );
    final Widget avatar = onTapAvatar == null
        ? avatarImage
        : Tooltip(
            message: context.l10n.editProfileImagesTitle,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTapAvatar,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    avatarImage,
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.amoledBlack,
                            width: 2.5,
                          ),
                        ),
                        child: Icon(
                          AppIcons.editImage,
                          size: 15,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
    final Widget identity = Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          profile.name,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            _InlineCountLink(
              count: data.followersCount,
              label: data.followersCount == 1
                  ? context.l10n.followerSingular
                  : context.l10n.followersPlural,
              onTap: onTapFollowers,
            ),
            const Text(
              '•',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            _InlineCountLink(
              count: data.followingCount,
              label: context.l10n.followingLower,
              onTap: onTapFollowing,
            ),
          ],
        ),
        if (hasBadges) ...[
          const SizedBox(height: 6),
          Wrap(
            alignment: centered ? WrapAlignment.center : WrapAlignment.start,
            spacing: 6,
            runSpacing: 4,
            children: [
              if (!isOwnProfile && data.isBlocked)
                _CompactBadge(label: context.l10n.blocked, color: scheme.error),
              if (!isOwnProfile && data.isFollower)
                _CompactBadge(
                  label: context.l10n.followsYou,
                  color: scheme.secondary,
                ),
              if (data.donatorBadge != null &&
                  data.donatorBadge!.trim().isNotEmpty)
                _CompactBadge(
                  label: data.donatorBadge!,
                  color: AppTheme.scoreAmber,
                ),
              if (data.createdDate != null)
                _CompactBadge(
                  label: context.l10n.sinceYear(data.createdDate!.year),
                  color: AppTheme.textSecondary,
                ),
            ],
          ),
        ],
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, centered ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (centered) ...[
            Center(child: TabPart(TabPartKind.cover, child: avatar)),
            const SizedBox(height: 12),
            Center(child: TabPart(TabPartKind.text, child: identity)),
          ] else
            Row(
              children: [
                avatar,
                const SizedBox(width: 14),
                Expanded(child: identity),
              ],
            ),
          if (!isOwnProfile &&
              (onToggleFollow != null || onTapCompare != null)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                if (onToggleFollow != null)
                  Expanded(
                    child: _PillButton(
                      // Following is the settled state: the dark pill leaves
                      // the accent to Compare.
                      primary: !data.isFollowing,
                      onPressed: isTogglingFollow ? null : onToggleFollow,
                      icon: data.isFollowing
                          ? AppIcons.unfollow
                          : AppIcons.follow2,
                      label: data.isFollowing
                          ? context.l10n.following
                          : context.l10n.follow,
                    ),
                  ),
                if (onToggleFollow != null && onTapCompare != null)
                  const SizedBox(width: 10),
                if (onTapCompare != null)
                  Expanded(
                    child: _PillButton(
                      primary: onToggleFollow == null || data.isFollowing,
                      onPressed: onTapCompare,
                      icon: AppIcons.compare,
                      label: context.l10n.compare,
                    ),
                  ),
              ],
            ),
          ],
          if (data.cleanAbout.isNotEmpty) ...[
            const SizedBox(height: 12),
            TabPart(
              TabPartKind.rest,
              child: GestureDetector(
                onTap: onToggleAbout,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: AppTheme.solidBlockDecoration(radius: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.cleanAbout,
                        maxLines: aboutExpanded ? null : 3,
                        overflow: aboutExpanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                      ),
                      if (data.cleanAbout.length > 110) ...[
                        const SizedBox(height: 4),
                        Text(
                          aboutExpanded
                              ? context.l10n.showLess
                              : context.l10n.readFullBio,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A full-width rounded action: accent fill, or the flat surface.
class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.primary,
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final bool primary;
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(44),
        shape: const StadiumBorder(),
        backgroundColor: primary ? scheme.primary : AppTheme.surfaceElevated,
        foregroundColor: primary ? scheme.onPrimary : AppTheme.textPrimary,
        textStyle: TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      ),
      icon: Icon(icon, size: 17),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

class _InlineCountLink extends StatelessWidget {
  const _InlineCountLink({
    required this.count,
    required this.label,
    required this.onTap,
  });

  final int count;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Text.rich(
          TextSpan(
            style: const TextStyle(fontSize: 12.5),
            children: [
              TextSpan(
                text: '$count ',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              TextSpan(
                text: label,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactBadge extends StatelessWidget {
  const _CompactBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
