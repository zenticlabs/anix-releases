import 'package:anix/domain/models/feed_audience.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:flutter/material.dart';

/// Whose activities the Feed lists: everyone's, the friends', or one friend's,
/// picked by the face. The last pill leads to the rest of the friends, or to
/// new people when all of them are here.
class FriendPills extends StatelessWidget {
  const FriendPills({
    super.key,
    required this.viewModel,
    required this.onSeeAll,
    required this.onFindPeople,
  });

  final FeedViewModel viewModel;
  final VoidCallback onSeeAll;
  final VoidCallback onFindPeople;

  static const double _face = 32;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    final shortcuts = vm.friendShortcuts;
    final hasMore = vm.friendsTotal > shortcuts.length;
    PillTab pill(String label, FeedAudience audience) => PillTab(
      label: label,
      active: vm.audience == audience,
      onTap: () => vm.showAudience(audience),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Row(
        spacing: 8,
        children: [
          pill(l10n.feedTabAll, const FeedAudience.everyone()),
          pill(l10n.feedTabFriends, const FeedAudience.friends()),
          for (final friend in shortcuts)
            PillTab(
              key: ValueKey('friend_pill_${friend.id}'),
              label: friend.name,
              active: vm.audience.friend?.id == friend.id,
              onTap: () => vm.showAudience(FeedAudience.one(friend)),
              leading: MediaCover(
                imageUrl: friend.avatarUrl,
                width: _face,
                height: _face,
                borderRadius: _face / 2,
                hero: false,
              ),
              trailing: vm.isPinned(friend.id)
                  ? Icon(
                      AppIcons.pinned,
                      size: 13,
                      color: vm.audience.friend?.id == friend.id
                          ? AppTheme.amoledBlack
                          : Theme.of(context).colorScheme.primary,
                    )
                  : null,
            ),
          PillTab(
            label: hasMore ? l10n.seeAll : l10n.findPeopleAction,
            active: false,
            onTap: hasMore ? onSeeAll : onFindPeople,
          ),
        ],
      ),
    );
  }
}
