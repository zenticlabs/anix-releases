import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:flutter/material.dart';

/// A title on its series' page, laid out as the calendar's rows with the year
/// in place of the time: cover, name and the user's score, or [onPlan] while
/// it isn't on the list.
class SeriesPartRow extends StatelessWidget {
  const SeriesPartRow({
    super.key,
    required this.part,
    required this.order,
    required this.isFavorite,
    required this.onTap,
    required this.onOpenDetails,
    required this.onPlan,
  });

  final SeriesPart part;

  /// Its turn in the page's opening ([SeriesOpening]).
  final int order;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onOpenDetails;

  /// Null while it is being saved.
  final VoidCallback? onPlan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = part.media;
    final entry = part.entry;
    final accent = Theme.of(context).colorScheme.primary;
    final details = [
      ?part.relation?.relationLabel(l10n),
      if (media.format == 'MOVIE')
        media.formatLabel(l10n)
      else if (media.episodes case final episodes?)
        l10n.seriesEpisodes(episodes),
      if (!media.isReleased) media.premiereLabel(l10n) ?? l10n.comingSoon,
      // Beside the relation it would take a second line, and the button says it.
      if (entry == null && part.relation == null) l10n.seriesNotOnList,
    ].join(' • ');
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: SeriesReveal(
                    order: order,
                    offset: const Offset(18, 0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${media.releaseYear ?? ''}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: entry == null
                              ? AppTheme.textMuted
                              : AppTheme.textPrimary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: onOpenDetails,
                  child: SeriesSpot(
                    id: media.id,
                    radius: 9,
                    order: order,
                    child: MediaCover(
                      imageUrl: media.bestCover,
                      coverColorHex: media.coverColorHex,
                      width: 52,
                      height: 72,
                      borderRadius: 9,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: SeriesReveal(
                    order: order,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          seriesPartName(l10n, part),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text.rich(
                          TextSpan(
                            text: details,
                            children: [
                              if (entry != null && !part.isCompleted)
                                TextSpan(
                                  text:
                                      '${details.isEmpty ? '' : ' • '}'
                                      '${entry.status.labelFor(l10n, media.type)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: accent,
                                  ),
                                ),
                              if (isFavorite) ...[
                                const TextSpan(text: ' • '),
                                const WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Icon(
                                    AppIcons.star,
                                    size: 12,
                                    color: AppTheme.scoreAmber,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${l10n.seriesFavorite}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (entry == null)
                  SeriesReveal(
                    order: order,
                    child: Opacity(
                      opacity: onPlan == null ? 0.5 : 1,
                      child: EntrySubtleActionButton(
                        onTap: onPlan ?? () {},
                        minHeight: 36,
                        radius: 18,
                        padding: 14,
                        child: Text(
                          l10n.seriesPlan,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ),
                  )
                else if (entry.score > 0)
                  SeriesReveal(order: order, child: SeriesScore(entry.score)),
              ],
            ),
          ),
          SeriesReveal(
            order: order,
            offset: const Offset(-60, 0),
            child: const Divider(
              height: 1,
              thickness: 1,
              color: AppTheme.surfaceElevated,
            ),
          ),
        ],
      ),
    );
  }
}
