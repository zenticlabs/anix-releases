import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_state.dart';
import 'package:flutter/material.dart';

/// The list for who has not signed in.
class MyListSignedOut extends StatelessWidget {
  const MyListSignedOut({super.key, required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: HorizonColors.page,
      body: SafeArea(
        bottom: false,
        child: ListView(
          primary: true,
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.myList,
                  style: const TextStyle(
                    fontSize: 23,
                    height: 1.3,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w700,
                    color: HorizonColors.text,
                  ),
                ),
              ),
            ),
            MyListState(
              pose: SuriPose.linkingAccount,
              title: l10n.stateSignedOut,
              message: l10n.stateSignedOutBody,
              actions: [
                (
                  label: l10n.signInWithAniList,
                  icon: null,
                  onTap: onSignIn,
                  isMain: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
