import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The top of a discussion: its title once the page's own is out of sight,
/// the bell that follows it and the way to AniList's site.
class ForumThreadBar extends StatelessWidget implements PreferredSizeWidget {
  const ForumThreadBar({
    super.key,
    required this.thread,
    required this.showsTitle,
    required this.isFollowed,
    this.onToggleFollow,
  });

  final ForumThread thread;
  final ValueListenable<bool> showsTitle;
  final bool isFollowed;

  /// Null when it can't be followed.
  final VoidCallback? onToggleFollow;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final siteUrl = thread.siteUrl ?? '';
    return AppBar(
      backgroundColor: AppTheme.amoledBlack,
      title: ValueListenableBuilder<bool>(
        valueListenable: showsTitle,
        builder: (context, showsTitle, _) => AnimatedSwitcher(
          duration: AppMotion.of(context, AppMotion.section),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, ?current],
          ),
          child: Text(
            showsTitle ? thread.shortTitle : l10n.discussion,
            key: ValueKey(showsTitle),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ),
      actions: [
        if (onToggleFollow != null)
          IconButton(
            onPressed: onToggleFollow,
            icon: Icon(isFollowed ? AppIcons.bell : AppIcons.bellOffOutline),
            color: isFollowed ? Theme.of(context).colorScheme.primary : null,
            tooltip: isFollowed ? l10n.unfollowThread : l10n.followThread,
          ),
        if (siteUrl.isNotEmpty)
          IconButton(
            onPressed: () => openExternalLink(context, siteUrl),
            icon: const Icon(AppIcons.openExternal),
            tooltip: l10n.openOnAniList,
          ),
      ],
    );
  }
}
