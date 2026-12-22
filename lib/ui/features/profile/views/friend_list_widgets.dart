import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

class FriendListEntryCard extends StatelessWidget {
  const FriendListEntryCard({
    super.key,
    required this.entry,
    required this.friendScoreFormat,
    required this.myEntry,
    required this.myScoreFormat,
    required this.useDynamicCoverTheme,
    required this.onTap,
    this.onQuickPlan,
  });

  final MediaListEntry entry;
  final String friendScoreFormat;
  final MediaListEntry? myEntry;
  final String myScoreFormat;
  final bool useDynamicCoverTheme;
  final VoidCallback onTap;
  final VoidCallback? onQuickPlan;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = entry.media;
    final coverAccent = useDynamicCoverTheme
        ? DynamicColorUtils.parseHex(media.coverColorHex)
        : null;
    final accent = coverAccent != null
        ? DynamicColorUtils.vibrantOnDark(coverAccent, fallback: scheme.primary)
        : scheme.primary;

    final total = media.totalUnits;
    final isPlanning = entry.status == MediaListStatus.planning;
    final isCompleted = entry.status == MediaListStatus.completed;
    final showProgressBar = !isPlanning && !isCompleted;
    final genresText = media.genres.take(3).join(' • ');
    final progressText = total != null
        ? '${entry.progress} / $total ${media.unitLabel(context.l10n)}'
        : '${entry.progress} ${media.unitLabel(context.l10n)}';

    return Material(
      color: AppTheme.surfaceElevated,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 126),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 88,
                  child: MediaCover(
                    imageUrl: media.bestCover,
                    coverColorHex: media.coverColorHex,
                    borderRadius: 0,
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(13, 11, 11, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    media.title.userPreferred,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                if (entry.score > 0) ...[
                                  const SizedBox(width: 8),
                                  AppScoreBadge(
                                    score100: AppScoreBadge.inferScore100(
                                      entry.score,
                                      scoreFormat: friendScoreFormat,
                                    ),
                                    displayText:
                                        MediaListQuery.formatScoreValue(
                                          entry.score,
                                          scoreFormat: friendScoreFormat,
                                        ),
                                    slashDenominator:
                                        AppScoreBadge.denominatorForFormat(
                                          friendScoreFormat,
                                          rawScore: entry.score,
                                        ),
                                    emphasizeMinimal: true,
                                  ),
                                ],
                              ],
                            ),
                            if (genresText.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                genresText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 7,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  media.seasonYear != null
                                      ? '${media.formatLabel(context.l10n)} • ${media.seasonYear}'
                                      : media.formatLabel(context.l10n),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                _FriendMetaPill(
                                  label: entry.status.labelFor(
                                    context.l10n,
                                    media.type,
                                  ),
                                  color: accent,
                                ),
                                if (media.averageScore != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        AppIcons.starOutline,
                                        size: 12.5,
                                        color: AppTheme.textMuted,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        AppScoreBadge.communityText(
                                          media.averageScore!,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textMuted,
                                          fontFeatures: AppTheme.tabularFigures,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (showProgressBar &&
                                entry.progressRatio != null) ...[
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: entry.progressRatio,
                                  minHeight: 5.5,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.08,
                                  ),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    accent,
                                  ),
                                ),
                              ),
                            ],
                            SizedBox(height: showProgressBar ? 7 : 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    isPlanning && entry.progress == 0
                                        ? (total != null
                                              ? '$total ${media.unitLabel(context.l10n)}'
                                              : media.statusLabel(context.l10n))
                                        : progressText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textSecondary,
                                      fontFeatures: AppTheme.tabularFigures,
                                    ),
                                  ),
                                ),
                                if (myEntry == null && onQuickPlan != null)
                                  Material(
                                    color: AppTheme.surfaceCard,
                                    borderRadius: BorderRadius.circular(10),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: onQuickPlan,
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              AppIcons.bookmarkAdd,
                                              size: 14,
                                              color: AppTheme.textPrimary,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              context.l10n.save,
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppTheme.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (myEntry != null) ...[
                              const SizedBox(height: 6),
                              _OnYourListLine(
                                entry: myEntry!,
                                scoreFormat: myScoreFormat,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "On your list: Watching · 8" under a friend's entry.
class _OnYourListLine extends StatelessWidget {
  const _OnYourListLine({required this.entry, required this.scoreFormat});

  final MediaListEntry entry;
  final String scoreFormat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = entry.status.labelFor(context.l10n, entry.media.type);
    final detail = entry.score > 0
        ? '$status · ${MediaListQuery.formatScoreValue(entry.score, scoreFormat: scoreFormat)}'
        : status;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${context.l10n.onYourList}: '),
          TextSpan(
            text: detail,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: scheme.secondary,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 11.5, color: AppTheme.textSecondary),
    );
  }
}

class _FriendMetaPill extends StatelessWidget {
  const _FriendMetaPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
