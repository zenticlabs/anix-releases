import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';

/// What AniX's forum keeps about who writes in it.
class AniXKeptSheet extends StatelessWidget {
  const AniXKeptSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 14),
            Text(l10n.aniXKeeps, style: AppTheme.sectionTitleStyle),
            const SizedBox(height: 6),
            for (final (icon, text) in [
              (AppIcons.person, l10n.aniXKeepsName),
              (AppIcons.edit, l10n.aniXKeepsPosts),
              (AppIcons.lock, l10n.aniXKeepsNoAccess),
              (AppIcons.info, l10n.aniXKeepsOnlyHere),
              (AppIcons.delete, l10n.aniXKeepsErase),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Icon(icon, size: 21, color: AppTheme.textSecondary),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        text,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.4,
                          color: AppTheme.textReading,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
