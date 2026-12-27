import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Joins the ones who want what a thread asks, or have the same problem.
class AniXWantButton extends StatelessWidget {
  const AniXWantButton({super.key, required this.thread, required this.onTap});

  final AniXThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOn = thread.isVoted;
    return Semantics(
      selected: isOn,
      child: OutlinedButton.icon(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 17),
          shape: const StadiumBorder(),
          side: BorderSide(
            color: isOn ? AppTheme.textPrimary : AppTheme.borderSubtle,
          ),
          backgroundColor: isOn ? AppTheme.textPrimary : null,
          foregroundColor: isOn ? AppTheme.amoledBlack : AppTheme.textPrimary,
          textStyle: const TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        icon: const Icon(AppIcons.arrowUp, size: 16),
        label: Text('${thread.type.tooLabel(context.l10n)}  ${thread.votes}'),
      ),
    );
  }
}
