import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The small white pill at the end of a person's row.
class PersonRowButton extends StatelessWidget {
  const PersonRowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.quiet = false,
  });

  /// Follow, or that they are followed already.
  PersonRowButton.follow(
    BuildContext context, {
    super.key,
    required bool isFollowing,
    required this.onPressed,
  }) : label = isFollowing ? context.l10n.following : context.l10n.follow,
       quiet = isFollowing;

  final String label;
  final VoidCallback onPressed;

  /// On the flat surface instead of white.
  final bool quiet;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: quiet ? AppTheme.surfaceElevated : AppTheme.textPrimary,
      foregroundColor: quiet ? AppTheme.textSecondary : AppTheme.amoledBlack,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      minimumSize: const Size(0, 38),
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: const TextStyle(
        fontFamily: AppTheme.fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w800,
      ),
    ),
    child: Text(label),
  );
}
