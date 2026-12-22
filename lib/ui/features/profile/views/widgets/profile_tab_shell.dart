import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:flutter/material.dart';

/// The profile tab before there's a profile to show (guest, first load):
/// a plain header with the settings button above [child].
class ProfileTabShell extends StatelessWidget {
  const ProfileTabShell({
    super.key,
    required this.onOpenSettings,
    required this.child,
  });

  final VoidCallback onOpenSettings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      body: SafeArea(
        child: Column(
          children: [
            AppTabHeader(
              title: context.l10n.profileTitle,
              trailing: IconButton(
                onPressed: onOpenSettings,
                icon: const Icon(AppIcons.settings),
                tooltip: context.l10n.settings,
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
