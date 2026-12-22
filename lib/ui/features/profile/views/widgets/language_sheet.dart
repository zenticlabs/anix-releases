import 'package:anix/core/config/app_language.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Lets the user pick the app language; returns the choice, or null when the
/// sheet is dismissed.
Future<AppLanguage?> showLanguageSheet(
  BuildContext context, {
  required AppLanguage current,
}) {
  return showModalBottomSheet<AppLanguage>(
    context: context,
    showDragHandle: true,
    builder: (context) => LanguageSheet(current: current),
  );
}

class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key, required this.current});

  final AppLanguage current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                context.l10n.language,
                style: AppTheme.sectionTitleStyle,
              ),
            ),
            for (final language in AppLanguage.values)
              ListTile(
                minTileHeight: 52,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                title: Text(
                  language.label(context.l10n),
                  style: TextStyle(
                    fontWeight: language == current
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
                trailing: language == current
                    ? Icon(AppIcons.check, color: scheme.primary)
                    : null,
                onTap: () => Navigator.of(context).pop(language),
              ),
          ],
        ),
      ),
    );
  }
}
