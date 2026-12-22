import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:flutter/material.dart';

/// The shared titles whose two scores are furthest apart.
class DuoDisagreementsCard extends StatelessWidget {
  const DuoDisagreementsCard({
    super.key,
    required this.items,
    required this.friendName,
    required this.onOpenMedia,
  });

  final List<DuoScoredTitle> items;
  final String friendName;
  final ValueChanged<Media> onOpenMedia;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    Widget score(double value, Color color) => Text(
      value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1),
      style: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: color,
        fontFeatures: AppTheme.tabularFigures,
      ),
    );

    return SolidBlock(
      header: StatsBlockHeader(title: l10n.duoDisagreeTitle),
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          for (final item in items)
            InkWell(
              onTap: () => onOpenMedia(item.media),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    MediaCover(
                      imageUrl: item.media.bestCover,
                      coverColorHex: item.media.coverColorHex,
                      width: 46,
                      height: 64,
                      borderRadius: 8,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.media.title.userPreferred,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.mine > item.friend
                                ? l10n.duoYouLikedMore
                                : l10n.duoNameLikedMore(friendName),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    score(item.mine, scheme.primary),
                    const SizedBox(width: 12),
                    score(item.friend, scheme.secondary),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
