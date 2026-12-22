import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One of the friend's titles you don't have, laid out like the shared rows:
/// cover, title, the friend's status and score. A long press adds it to your
/// Planning list ([onSave]); a check marks it once it's there. Sits on the
/// page between hairlines.
class DuoExclusiveRow extends StatelessWidget {
  const DuoExclusiveRow({
    super.key,
    required this.entry,
    required this.scoreFormat,
    required this.isOnMyList,
    required this.isAdding,
    required this.onTap,
    required this.onSave,
  });

  /// The friend's entry.
  final MediaListEntry entry;
  final String scoreFormat;
  final bool isOnMyList;
  final bool isAdding;
  final VoidCallback onTap;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = entry.media;
    final total = media.totalUnits;
    final unit = media.unitLabel(context.l10n);
    final progress = total != null
        ? '${entry.progress}/$total $unit'
        : '${entry.progress} $unit';

    return InkWell(
      onTap: onTap,
      onLongPress: isOnMyList || isAdding
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onSave();
            },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppTheme.surfaceElevated)),
        ),
        child: Row(
          children: [
            MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              width: 46,
              height: 66,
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
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${entry.status.labelFor(context.l10n, media.type)} · $progress',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  if (isOnMyList || isAdding) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (isAdding)
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 1.6),
                          )
                        else
                          Icon(
                            AppIcons.checkCircle,
                            size: 14,
                            color: scheme.primary,
                          ),
                        if (isOnMyList) ...[
                          const SizedBox(width: 4),
                          Text(
                            context.l10n.onYourList,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            SizedBox(
              width: 36,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  entry.score > 0
                      ? MediaListQuery.formatScoreValue(
                          entry.score,
                          scoreFormat: scoreFormat,
                        )
                      : '–',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: entry.score > 0
                        ? scheme.secondary
                        : AppTheme.textMuted,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
