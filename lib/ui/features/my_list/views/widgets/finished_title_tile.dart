import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// A cover to pick or leave out, its name and length below. The picture keeps
/// its own light either way: the edge and the mark say which.
class FinishedTitleTile extends StatelessWidget {
  const FinishedTitleTile({
    super.key,
    required this.entry,
    required this.isPicked,
    required this.onTap,
  });

  final MediaListEntry entry;
  final bool isPicked;
  final VoidCallback? onTap;

  static const _radius = 14.0;

  @override
  Widget build(BuildContext context) {
    final media = entry.media;
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      selected: isPicked,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(_radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 0.7,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MediaCover(
                    imageUrl: media.bestCover,
                    coverColorHex: media.coverColorHex,
                    hero: false,
                  ),
                  if (isPicked)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: accent, width: 2.5),
                        borderRadius: BorderRadius.circular(_radius),
                      ),
                    ),
                  Positioned(
                    top: 7,
                    right: 7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppTheme.amoledBlack.withValues(
                          alpha: isPicked ? 1 : 0.8,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: 28,
                        child: Icon(
                          isPicked ? AppIcons.radioOn : AppIcons.radioOff2,
                          size: isPicked ? 26 : 20,
                          color: isPicked ? accent : AppTheme.textReading,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              media.title.userPreferred,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${media.totalUnits ?? entry.progress} '
              '${media.unitLabel(context.l10n)}',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
