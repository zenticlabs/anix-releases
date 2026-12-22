import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Explains that AniList only changes the avatar and banner on its site;
/// returns true when the user chooses to open AniList's settings.
Future<bool?> showEditProfileImagesSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) => const EditProfileImagesSheet(),
  );
}

class EditProfileImagesSheet extends StatelessWidget {
  const EditProfileImagesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.editProfileImagesTitle,
              style: AppTheme.sectionTitleStyle,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.editProfileImagesBody,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(AppIcons.openExternal, size: 20),
              label: Text(context.l10n.editProfileImagesAction),
            ),
          ],
        ),
      ),
    );
  }
}
