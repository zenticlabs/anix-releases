import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:flutter/material.dart';

/// Bell in the Feed header with the unread-notifications badge.
class FeedNotificationsButton extends StatelessWidget {
  const FeedNotificationsButton({
    super.key,
    required this.unreadCount,
    required this.onPressed,
  });

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return HeaderIconButton(
      onPressed: onPressed,
      tooltip: context.l10n.notifications,
      icon: Badge(
        isLabelVisible: unreadCount > 0,
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
        label: Text(
          unreadCount > 99 ? '99+' : '$unreadCount',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
        ),
        child: Icon(unreadCount > 0 ? AppIcons.bell : AppIcons.bellOutline),
      ),
    );
  }
}
