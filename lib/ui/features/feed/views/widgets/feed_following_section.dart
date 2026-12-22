import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/feed/views/widgets/add_following_user_button.dart';
import 'package:anix/ui/features/feed/views/widgets/following_avatar_chip.dart';
import 'package:anix/ui/features/feed/views/widgets/following_banner_card.dart';
import 'package:flutter/material.dart';

/// "Seguindo" avatars (or the empty hint) and the "Acompanhando Agora" row,
/// as slivers.
class FeedFollowingSection extends StatelessWidget {
  const FeedFollowingSection({
    super.key,
    required this.followingUsers,
    required this.watchingGroups,
    required this.onAddUser,
    required this.onOpenUser,
    required this.onOpenMedia,
    this.viewerAvatarUrl,
    this.watchingOrder = 0,
    this.onWatchingSettled,
  });

  final List<SocialUserSummary> followingUsers;
  final List<FollowingMediaGroup> watchingGroups;
  final VoidCallback onAddUser;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<Media> onOpenMedia;
  final String? viewerAvatarUrl;

  /// Changes when the watching row must go back to its start.
  final int watchingOrder;

  /// Called with the card in front once the watching row stops moving.
  final ValueChanged<int>? onWatchingSettled;

  static const double _cardGap = 10;

  static const double _cardExtent = FollowingBannerCard.width + _cardGap;

  bool _onWatchingScrollEnd(ScrollEndNotification notification) {
    final metrics = notification.metrics;
    final last = watchingGroups.length - 1;
    onWatchingSettled?.call(
      metrics.pixels >= metrics.maxScrollExtent - 1
          ? last
          : (metrics.pixels / _cardExtent).round().clamp(0, last),
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final extraScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0) - 1.0;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              context.l10n.following,
              style: AppTheme.sectionTitleStyle,
            ),
          ),
        ),
        if (followingUsers.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  AddFollowingUserButton(onTap: onAddUser),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.feedNoFollowing,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: SizedBox(
              height: 82 + extraScale * 24,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                scrollDirection: Axis.horizontal,
                itemCount: followingUsers.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 4),
                itemBuilder: (context, index) {
                  if (index == followingUsers.length) {
                    return AddFollowingUserButton(onTap: onAddUser);
                  }
                  final user = followingUsers[index];
                  return FollowingAvatarChip(
                    key: ValueKey('feed_user_${user.id}'),
                    user: user,
                    onTap: () => onOpenUser(user.name),
                  );
                },
              ),
            ),
          ),
        if (watchingGroups.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 22, 16, 12),
              child: Text(
                context.l10n.watchingNow,
                style: AppTheme.sectionTitleStyle,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: FollowingBannerCard.height + extraScale * 34,
              child: NotificationListener<ScrollEndNotification>(
                onNotification: _onWatchingScrollEnd,
                child: ListView.separated(
                  key: ValueKey(watchingOrder),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: watchingGroups.length,
                  separatorBuilder: (_, _) => const SizedBox(width: _cardGap),
                  itemBuilder: (context, index) {
                    final group = watchingGroups[index];
                    return FollowingBannerCard(
                      key: ValueKey('feed_watch_${group.media.id}'),
                      group: group,
                      viewerAvatarUrl: viewerAvatarUrl,
                      onTap: () => onOpenMedia(group.media),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
