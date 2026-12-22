import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:flutter/material.dart';

/// Top of the notification settings, shown only when Android blocks the
/// app's notifications (offers to allow them) or may hold them to save
/// battery (offers to exempt the app).
class PhoneNotificationsBanner extends StatelessWidget {
  const PhoneNotificationsBanner({super.key, required this.viewModel});

  final PhoneNotificationsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (!viewModel.allowed) {
          return _BannerCard(
            color: scheme.error,
            icon: AppIcons.bellOff,
            text: context.l10n.phoneNotificationsBlocked,
            actionLabel: context.l10n.phoneNotificationsAllow,
            onAction: viewModel.requestPermission,
          );
        }
        if (!viewModel.backgroundUnrestricted) {
          return _BannerCard(
            color: scheme.primary,
            icon: AppIcons.battery,
            text: context.l10n.phoneNotificationsBattery,
            actionLabel: context.l10n.phoneNotificationsAllow,
            onAction: viewModel.allowBackground,
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.color,
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  final Color color;
  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SolidBlock(
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}
