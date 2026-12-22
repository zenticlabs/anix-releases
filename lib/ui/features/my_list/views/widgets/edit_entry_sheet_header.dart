import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';

/// Top of the entry editor, flat: drag handle,
/// cover, title and subtitle (tap opens the details page), a compact
/// "open page" button and close.
class EditEntrySheetHeader extends StatelessWidget {
  const EditEntrySheetHeader({
    super.key,
    required this.media,
    required this.isSaving,
    this.onOpenDetails,
  });

  final Media media;
  final bool isSaving;

  /// Closes the sheet and opens the details page; null hides the shortcut.
  final VoidCallback? onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final total = media.totalUnits;
    final subtitleParts = <String>[
      media.formatLabel(context.l10n),
      if (total != null) '$total ${media.unitLabel(context.l10n)}',
      if (media.status != null) media.statusLabel(context.l10n),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        const SheetDragHandle(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: (!isSaving && onOpenDetails != null)
                      ? onOpenDetails
                      : null,
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    children: [
                      MediaCover(
                        imageUrl: media.bestCover,
                        coverColorHex: media.coverColorHex,
                        width: 42,
                        height: 58,
                        borderRadius: 8,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              media.title.userPreferred,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitleParts.join(' • '),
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
                    ],
                  ),
                ),
              ),
              if (onOpenDetails != null)
                IconButton(
                  onPressed: isSaving ? null : onOpenDetails,
                  icon: const Icon(
                    AppIcons.openExternal,
                    color: AppTheme.textSecondary,
                  ),
                  tooltip: media.type == MediaType.anime
                      ? context.l10n.viewAnimePage
                      : context.l10n.viewMangaPage,
                ),
              IconButton(
                onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                icon: const Icon(AppIcons.close, color: AppTheme.textMuted),
                tooltip: context.l10n.close,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
