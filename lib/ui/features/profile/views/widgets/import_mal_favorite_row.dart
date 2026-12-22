import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A MAL favorite with its AniList match and a switch to import it.
class ImportMalFavoriteRow extends StatelessWidget {
  const ImportMalFavoriteRow({
    super.key,
    required this.item,
    required this.onChanged,
  });

  final MalFavoriteItem item;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final thumbUrl = item.aniListImageUrl ?? item.imageUrl;
    final displayTitle =
        item.aniListName != null &&
            item.aniListName!.toLowerCase() != item.name.toLowerCase()
        ? '${item.name} → ${item.aniListName}'
        : item.name;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      child: Row(
        children: [
          Checkbox(
            value: item.alreadyFavorited ? true : item.selected,
            onChanged: (!item.isMatched || item.alreadyFavorited)
                ? null
                : (v) => onChanged(v ?? false),
            visualDensity: VisualDensity.compact,
          ),
          if (thumbUrl != null && thumbUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: thumbUrl,
                width: 28,
                height: 36,
                fit: BoxFit.cover,
                memCacheWidth: (28 * MediaQuery.devicePixelRatioOf(context))
                    .round(),
                errorWidget: (_, _, _) => const SizedBox(
                  width: 28,
                  height: 36,
                  child: Icon(AppIcons.noImage, size: 14),
                ),
              ),
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  item.alreadyFavorited
                      ? context.l10n.favoriteAlreadySaved(
                          item.category.label(context.l10n),
                        )
                      : !item.isMatched
                      ? context.l10n.favoriteNoMatch(
                          item.category.label(context.l10n),
                        )
                      : item.category.label(context.l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
