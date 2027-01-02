import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// One episode in the airing calendar, on the page between hairlines: the
/// time on the left ([showTime] off repeats the row above's), then cover,
/// title and time left. The next one to air ([isNext]) has its time in the
/// accent color; aired ones are dimmed.
class AiringCalendarRow extends StatelessWidget {
  const AiringCalendarRow({
    super.key,
    required this.item,
    required this.inMyList,
    required this.onTap,
    this.showTime = true,
    this.isNext = false,
  });

  final AiringScheduleItem item;
  final bool inMyList;
  final bool showTime;
  final bool isNext;
  final VoidCallback onTap;

  static String timeOf(AiringScheduleItem item) =>
      DateFormat('HH:mm').format(item.episodeInfo.airingDateTime);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final countdown = item.episodeInfo.formattedCountdown;
    final aired = countdown == null;
    final episode = item.episodeInfo.episode;
    final time = timeOf(item);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppTheme.surfaceElevated)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 46,
              child: showTime
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        time,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: isNext
                              ? scheme.primary
                              : aired
                              ? AppTheme.textMuted
                              : AppTheme.textPrimary,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    )
                  : Semantics(label: time),
            ),
            const SizedBox(width: 12),
            // A veil of the page's color, not an opacity: no layer per frame.
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                color: aired
                    ? AppTheme.amoledBlack.withValues(alpha: 0.4)
                    : null,
              ),
              child: MediaCover(
                imageUrl: item.media.bestCover,
                coverColorHex: item.media.coverColorHex,
                width: 44,
                height: 60,
                borderRadius: 8,
              ),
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
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: aired
                          ? AppTheme.textSecondary
                          : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text.rich(
                    TextSpan(
                      text: aired
                          ? context.l10n.calendarEpisodeAired(episode)
                          : context.l10n.calendarEpisodeIn(episode, countdown),
                      children: [
                        if (inMyList)
                          TextSpan(
                            text: ' · ${context.l10n.onYourList}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
