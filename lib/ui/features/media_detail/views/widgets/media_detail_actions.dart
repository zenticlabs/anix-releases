import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:flutter/material.dart';

/// What the viewer does with the title: its place on their list, one more
/// episode (and undo), the trailer.
class MediaDetailActions extends StatelessWidget {
  const MediaDetailActions({
    super.key,
    required this.media,
    required this.entry,
    required this.accent,
    required this.isSignedIn,
    required this.canUndo,
    required this.isIncrementing,
    required this.onEdit,
    required this.onIncrement,
    required this.onUndo,
    required this.onOpenUrl,
  });

  final Media media;

  /// Null when it isn't on the viewer's list.
  final MediaListEntry? entry;
  final Color accent;
  final bool isSignedIn;
  final bool canUndo;
  final bool isIncrementing;
  final VoidCallback onEdit;
  final VoidCallback onIncrement;
  final VoidCallback onUndo;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final entry = this.entry;
    final trailerUrl = media.trailer?.launchUrl;
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: onEdit,
            style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: DynamicColorUtils.contrastText(accent),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: Icon(entry == null ? AppIcons.add : AppIcons.edit, size: 19),
            label: Text(
              entry == null
                  ? context.l10n.addToList
                  : '${entry.status.labelFor(context.l10n, media.type)} (${entry.progress}${media.totalUnits != null ? '/${media.totalUnits}' : ''})',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        if (entry != null && isSignedIn) ...[
          const SizedBox(width: 10),
          InlineUndoSwitcher(
            child: canUndo
                ? Padding(
                    key: const ValueKey('detail_undo'),
                    padding: const EdgeInsets.only(right: 8),
                    child: InlineUndoPill(
                      height: 48,
                      borderRadius: 14,
                      compact: trailerUrl != null,
                      accentColor: accent,
                      onTap: onUndo,
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('detail_undo_empty')),
          ),
          // Nothing to add once complete or caught up.
          if (entry.canStep ||
              (entry.status == MediaListStatus.planning && media.isReleased))
            OutlinedButton(
              onPressed: isIncrementing ? null : onIncrement,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.scoreAmber,
                side: const BorderSide(color: AppTheme.borderSubtle),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                '+1',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
        if (trailerUrl != null) ...[
          const SizedBox(width: 10),
          IconButton.outlined(
            onPressed: () => onOpenUrl(trailerUrl),
            icon: const Icon(AppIcons.play),
            tooltip: context.l10n.watchTrailer,
            style: IconButton.styleFrom(
              padding: const EdgeInsets.all(13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
