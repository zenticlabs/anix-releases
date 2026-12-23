import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:flutter/material.dart';

class DuoHeaderCard extends StatelessWidget {
  const DuoHeaderCard({
    super.key,
    required this.comparison,
    required this.type,
    required this.typeSelector,
  });

  final DuoComparison comparison;
  final MediaType type;

  /// Between the affinity and the numbers (the anime and manga pills).
  final Widget typeSelector;

  void _showAffinitySheet(BuildContext context, ColorScheme scheme) {
    final breakdown = comparison.affinityBreakdown;
    final agreement = comparison.scoreAgreementPercent;
    final sharedMeans = comparison.sharedMeanScoresPer10;

    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetDragHandle(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    context.l10n.duoAffinityTitle(
                      comparison.compatibilityPercent,
                    ),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
              if (breakdown != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    breakdown.confidenceLabel(context.l10n),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                context.l10n.duoAffinityExplanation,
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.solidBlockDecoration(radius: 14),
                child: Column(
                  children: [
                    if (breakdown != null) ...[
                      _BreakdownRow(
                        label: context.l10n.duoScoreAlignment,
                        subtitle: breakdown.scoredCount > 0
                            ? context.l10n.duoScoreAlignmentDetail(
                                breakdown.relativeAlignmentPercent,
                                breakdown.directAgreementPercent,
                              )
                            : null,
                        value: '${breakdown.tastePercent}%',
                      ),
                      const SizedBox(height: 10),
                      _BreakdownRow(
                        label: context.l10n.duoGenreProfile,
                        value: breakdown.hasGenreSignal
                            ? '${breakdown.genreSimilarityPercent}%'
                            : context.l10n.noData,
                      ),
                      const SizedBox(height: 10),
                      _BreakdownRow(
                        label: context.l10n.duoActiveOverlap,
                        subtitle: context.l10n.duoActiveOverlapDetail(
                          breakdown.sharedActiveCount,
                        ),
                        value: '${breakdown.catalogOverlapPercent}%',
                      ),
                      const SizedBox(height: 10),
                      _BreakdownRow(
                        label: context.l10n.duoCommitmentFavorites,
                        subtitle: breakdown.sharedFavCount > 0
                            ? context.l10n.duoSharedFavorites(
                                breakdown.sharedFavCount,
                              )
                            : null,
                        value: '${breakdown.engagementPercent}%',
                      ),
                      if (breakdown.statusClashCount > 0) ...[
                        const SizedBox(height: 10),
                        _BreakdownRow(
                          label: context.l10n.duoClashes,
                          value: '${breakdown.statusClashCount}',
                        ),
                      ],
                    ] else ...[
                      _BreakdownRow(
                        label: context.l10n.duoTitlesInCommon,
                        value: '${comparison.shared.length}',
                      ),
                      const SizedBox(height: 8),
                      _BreakdownRow(
                        label: context.l10n.duoScoreAgreement(
                          comparison.bothScoredCount,
                        ),
                        value: agreement != null
                            ? '$agreement%'
                            : context.l10n.duoNoSharedScores,
                      ),
                    ],
                    if (sharedMeans != null) ...[
                      const SizedBox(height: 10),
                      _BreakdownRow(
                        label: context.l10n.duoSharedMean,
                        value: context.l10n.scoreVsScore(
                          ScoreScale.text(sharedMeans.myMean * 10),
                          ScoreScale.text(sharedMeans.friendMean * 10),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final genres = comparison.commonGenres.take(2).toList();
    final tasteValue =
        comparison.affinityBreakdown?.tastePercent ??
        comparison.scoreAgreementPercent;
    final watchingLabel = type == MediaType.anime
        ? context.l10n.watchingTogether
        : context.l10n.readingTogether;
    final genreStyle = TextStyle(
      fontWeight: FontWeight.w800,
      color: scheme.primary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RingAvatar(url: comparison.me.avatarUrl, color: scheme.primary),
            Transform.translate(
              offset: const Offset(-16, 0),
              child: _RingAvatar(
                url: comparison.friend.avatarUrl,
                color: scheme.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(text: context.l10n.duoYouAnd(comparison.friend.name)),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
        ),
        // The number itself opens the breakdown ("how it's calculated").
        Center(
          child: Semantics(
            button: true,
            label: context.l10n.duoHowCalculated,
            child: InkWell(
              onTap: () => _showAffinitySheet(context, scheme),
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                child: Column(
                  children: [
                    Text.rich(
                      TextSpan(
                        text: '${comparison.compatibilityPercent}',
                        children: const [
                          TextSpan(text: '%', style: TextStyle(fontSize: 24)),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 52,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                        color: AppTheme.textPrimary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.l10n.duoAffinityLabel,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          AppIcons.info,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: context.l10n.duoMostWatchedTogether),
                for (var i = 0; i < genres.length; i++) ...[
                  if (i > 0) const TextSpan(text: ' · '),
                  TextSpan(text: genres[i], style: genreStyle),
                ],
              ],
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
        const SizedBox(height: 16),
        typeSelector,
        const SizedBox(height: 16),
        SolidBlock(
          child: Row(
            // A label on two lines doesn't lift its number.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _HeaderMetric(
                  value: '${comparison.shared.length}',
                  label: context.l10n.inCommon,
                ),
              ),
              Expanded(
                child: _HeaderMetric(
                  value: '${comparison.sharedWatchingCount}',
                  label: watchingLabel,
                ),
              ),
              Expanded(
                child: _HeaderMetric(
                  value: tasteValue != null ? '$tasteValue%' : '—',
                  label: context.l10n.inScores,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RingAvatar extends StatelessWidget {
  const _RingAvatar({required this.url, required this.color});

  final String? url;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.amoledBlack,
        border: Border.all(color: color, width: 2),
      ),
      child: ClipOval(
        child: MediaCover(
          imageUrl: url,
          width: 68,
          height: 68,
          borderRadius: 34,
        ),
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.label,
    required this.value,
    this.subtitle,
  });

  final String label;
  final String value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 1),
                Text(
                  subtitle!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ],
    );
  }
}
