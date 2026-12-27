import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/face_fan.dart';
import 'package:anix/ui/core/tabs/tab_hero.dart';
import 'package:anix/ui/core/tabs/tab_page.dart';
import 'package:anix/ui/core/tabs/tab_picture_switch.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/widgets/friend_line.dart';
import 'package:anix/ui/features/feed/views/widgets/friend_pills.dart';
import 'package:anix/ui/features/feed/views/widgets/person_row.dart';
import 'package:anix/ui/features/feed/views/widgets/person_row_button.dart';
import 'package:flutter/material.dart';

/// The Feed once there is something to show.
class FeedPage extends StatelessWidget {
  const FeedPage({
    super.key,
    required this.viewModel,
    required this.viewerAvatarUrl,
    required this.titles,
    required this.actions,
    required this.selectionBar,
    required this.slivers,
    required this.controller,
    required this.onOpenFriends,
    required this.onFindPeople,
    required this.onOpenUser,
  });

  final FeedViewModel viewModel;
  final String? viewerAvatarUrl;
  final Widget? titles;
  final Widget? actions;

  /// Over the title row while activities are being picked.
  final Widget? selectionBar;
  final List<Widget> slivers;
  final ScrollController controller;
  final VoidCallback onOpenFriends;
  final VoidCallback onFindPeople;
  final ValueChanged<String> onOpenUser;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    final friends = vm.followingUsers;
    final hasFriends = friends.isNotEmpty;
    final faces = vm.recentPosters.isEmpty ? friends : vm.recentPosters;
    final openTop = hasFriends ? onOpenFriends : onFindPeople;
    return TabPage(
      actions: actions,
      controller: controller,
      // Also from the wait to what it brings.
      section: (vm.audience, vm.activities.isEmpty),
      overlay: selectionBar,
      onRefresh: () => vm.loadFeed(force: true),
      hero: TabHero(
        picture: TabPictureSwitch(media: vm.pictureTitle, sharpCover: true),
        leading: Semantics(
          button: true,
          label: l10n.friendsYours,
          child: GestureDetector(
            onTap: openTop,
            child: FaceFan(
              urls: hasFriends
                  ? [for (final user in faces.take(3)) user.avatarUrl]
                  : [viewerAvatarUrl],
              size: const Size.square(64),
              step: 40,
            ),
          ),
        ),
        title: l10n.feedTitle,
        titles: titles,
        line: _FriendsLine(
          text: l10n.friendsCount(vm.friendsTotal),
          onTap: openTop,
        ),
      ),
      belowHero: hasFriends ? _pills(context) : null,
      slivers: slivers,
    );
  }

  Widget _pills(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    final friend = vm.audience.friend;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FriendPills(
          viewModel: vm,
          onSeeAll: onOpenFriends,
          onFindPeople: onFindPeople,
        ),
        if (friend != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: PersonRow(
              user: friend,
              line: friendLine(
                l10n,
                friend,
                watching: vm.watchingOf(friend.id),
              ),
              onTap: () => onOpenUser(friend.name),
              trailing: PersonRowButton(
                label: l10n.navProfile,
                onPressed: () => onOpenUser(friend.name),
              ),
            ),
          ),
      ],
    );
  }
}

/// How many friends there are, leading to them. Tall enough to be tapped.
class _FriendsLine extends StatelessWidget {
  const _FriendsLine({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Row(
      children: [
        Flexible(child: TabHeroLine(text)),
        const SizedBox(width: 4),
        const Icon(
          AppIcons.chevronRight,
          size: 14,
          color: AppTheme.textSecondary,
        ),
      ],
    ),
  );
}
