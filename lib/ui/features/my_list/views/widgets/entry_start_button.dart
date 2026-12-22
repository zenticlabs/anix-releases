import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_step_button.dart';
import 'package:flutter/material.dart';

/// Starts a planned title; as round as the [EntryStepButton] ring.
class EntryStartButton extends StatelessWidget {
  const EntryStartButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.start,
      excludeSemantics: true,
      onTap: onTap,
      child: EntrySubtleActionButton(
        onTap: onTap,
        radius: 18,
        minHeight: 36,
        padding: 12,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(AppIcons.play, size: 16, color: AppTheme.textPrimary),
            const SizedBox(width: 4),
            Text(
              context.l10n.start,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
