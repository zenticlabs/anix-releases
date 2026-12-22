import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// My List for a guest: Suri with her checklist and a way to sign in.
class MyListSignedOut extends StatelessWidget {
  const MyListSignedOut({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      body: SafeArea(
        child: Column(
          children: [
            AppTabHeader(title: context.l10n.myList),
            Expanded(
              child: ErrorEmptyState(
                pose: SuriPose.emptyList,
                title: context.l10n.myListGuestTitle,
                message: context.l10n.myListGuestMessage,
                actionLabel: context.l10n.signInWithAniList,
                actionIcon: AppIcons.login,
                onAction: onSignIn,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
