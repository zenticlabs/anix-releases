import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Sheet header once a MAL profile is loaded, like the entry editor's media
/// header: who is being imported, what they have, and a way to change it.
class ImportMalProfileHeader extends StatelessWidget {
  const ImportMalProfileHeader({
    super.key,
    required this.preview,
    required this.onChangeProfile,
    required this.onClose,
  });

  final MalProfilePreview preview;

  /// Null while an import runs (nothing to change mid-way).
  final VoidCallback? onChangeProfile;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'MAL',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview.username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.malProfileSummary(
                    preview.animeEntries.length,
                    preview.mangaEntries.length,
                    preview.favorites.length,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (onChangeProfile != null)
            IconButton(
              onPressed: onChangeProfile,
              icon: const Icon(AppIcons.refresh, color: AppTheme.textSecondary),
              tooltip: l10n.changeMalProfile,
            ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(AppIcons.close, color: AppTheme.textMuted),
              tooltip: l10n.close,
            ),
        ],
      ),
    );
  }
}
