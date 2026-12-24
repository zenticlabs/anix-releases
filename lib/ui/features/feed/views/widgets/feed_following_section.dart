import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/feed/views/widgets/add_following_user_button.dart';
import 'package:anix/ui/features/feed/views/widgets/following_banner_card.dart';
import 'package:flutter/material.dart';

/// The titles friends are on now, as slivers; first, for who follows nobody
/// yet, the way to find people.
class FeedFollowingSection extends StatelessWidget {
  const FeedFollowingSection({
    super.key,
    required this.hasFriends,
    required this.watchingGroups,
    required this.onAddUser,
    required this.onOpenMedia,
    this.viewerAvatarUrl,
    this.watchingOrder = 0,
  });

  final bool hasFriends;
  final List<FollowingMediaGroup> watchingGroups;
  final VoidCallback onAddUser;
  final ValueChanged<Media> onOpenMedia;
  final String? viewerAvatarUrl;

  /// Changes when the watching row must go back to its start.
  final int watchingOrder;

  static const double _cardGap = 10;

  Widget _card(FollowingMediaGroup group, {bool fills = false}) =>
      FollowingBannerCard(
        key: ValueKey('feed_watch_${group.media.id}'),
        group: group,
        viewerAvatarUrl: viewerAvatarUrl,
        fills: fills,
        onTap: () => onOpenMedia(group.media),
      );

  @override
  Widget build(BuildContext context) {
    final extraScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 2.0) - 1.0;
    return SliverMainAxisGroup(
      slivers: [
        if (!hasFriends)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  AddFollowingUserButton(onTap: onAddUser),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.l10n.feedNoFollowing,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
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
              child: watchingGroups.length == 1
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _card(watchingGroups.single, fills: true),
                    )
                  : ListView.separated(
                      key: ValueKey(watchingOrder),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: watchingGroups.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: _cardGap),
                      itemBuilder: (context, index) =>
                          _card(watchingGroups[index]),
                    ),
            ),
          ),
        ],
      ],
    );
  }
}
