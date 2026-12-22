import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// How the people the viewer follows have this title on their lists.
class MediaDetailFollowingSection extends StatelessWidget {
  const MediaDetailFollowingSection({
    super.key,
    required this.media,
    required this.entries,
    required this.accent,
    required this.onOpenUser,
  });

  final Media media;
  final List<FollowingMediaEntry> entries;
  final Color accent;
  final ValueChanged<String> onOpenUser;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 18),
        MediaDetailSectionTitle(context.l10n.detailFollowingTitle),
        const SizedBox(height: 10),
        SizedBox(
          height: 74,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final f = entries[index];
              return InkWell(
                onTap: () => onOpenUser(f.user.name),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 220,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: DynamicColorUtils.tintedSurface(accent),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: accent.withValues(alpha: 0.28)),
                  ),
                  child: Row(
                    children: [
                      ClipOval(
                        child: MediaCover(
                          imageUrl: f.user.avatarUrl,
                          width: 38,
                          height: 38,
                          borderRadius: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    f.user.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                if (f.score > 0) ...[
                                  const SizedBox(width: 6),
                                  AppScoreBadge(
                                    score100: AppScoreBadge.inferScore100(
                                      f.score,
                                    ),
                                    displayText: f.score % 1 == 0
                                        ? f.score.toInt().toString()
                                        : f.score.toStringAsFixed(1),
                                    contextType: AppScoreContext.table,
                                    fontSize: 10.5,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${f.status.labelFor(context.l10n, media.type)} • ${f.progress} ${media.unitLabel(context.l10n)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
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
            },
          ),
        ),
      ],
    );
  }
}
