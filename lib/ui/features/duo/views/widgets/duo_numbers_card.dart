import 'dart:math' as math;

import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_person.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

/// Both people's totals, each pair as bars growing from the middle.
class DuoNumbersCard extends StatelessWidget {
  const DuoNumbersCard({
    super.key,
    required this.comparison,
    required this.stats,
    required this.type,
  });

  final DuoComparison comparison;
  final DuoStats stats;
  final MediaType type;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final mine = stats.mine;
    final friend = stats.friend;
    String count(num value) => formatStatsInt(l10n, value.toInt());
    String hours(num value) => formatStatsHours(l10n, value.toInt());
    String mean(num value) => value > 0 ? ScoreScale.text(value) : '–';

    return SolidBlock(
      header: StatsBlockHeader(title: l10n.duoSideBySide),
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: DuoPerson(
                  name: l10n.you,
                  avatarUrl: comparison.me.avatarUrl,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: DuoPerson(
                  name: comparison.friend.name,
                  avatarUrl: comparison.friend.avatarUrl,
                  color: scheme.secondary,
                  trailing: true,
                ),
              ),
            ],
          ),
          if (type == MediaType.anime) ...[
            _NumberRow(
              label: l10n.duoHoursWatched,
              mine: mine.minutesWatched,
              friend: friend.minutesWatched,
              format: hours,
            ),
            _NumberRow(
              label: l10n.duoEpisodes,
              mine: mine.episodesWatched,
              friend: friend.episodesWatched,
              format: count,
            ),
          ] else ...[
            _NumberRow(
              label: l10n.chapters,
              mine: mine.chaptersRead,
              friend: friend.chaptersRead,
              format: count,
            ),
            _NumberRow(
              label: l10n.duoVolumes,
              mine: mine.volumesRead,
              friend: friend.volumesRead,
              format: count,
            ),
          ],
          _NumberRow(
            label: l10n.duoTitles,
            mine: mine.count,
            friend: friend.count,
            format: count,
          ),
          _NumberRow(
            label: l10n.meanScore,
            mine: mine.meanScore,
            friend: friend.meanScore,
            format: mean,
          ),
        ],
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.label,
    required this.mine,
    required this.friend,
    required this.format,
  });

  final String label;
  final num mine;
  final num friend;
  final String Function(num value) format;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final top = math.max(1, math.max(mine, friend));

    Widget number(num value, num other, Alignment alignment) => Expanded(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Text(
          format(value),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: value >= other
                ? AppTheme.textPrimary
                : AppTheme.textSecondary,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ),
    );

    Widget bar(num value, Color color, Alignment alignment) => Expanded(
      child: Container(
        height: 8,
        alignment: alignment,
        decoration: BoxDecoration(
          color: AppTheme.borderSubtle,
          borderRadius: BorderRadius.circular(4),
        ),
        child: FractionallySizedBox(
          widthFactor: value <= 0 ? 0 : (value / top).clamp(0.03, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const SizedBox(height: 8),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        children: [
          Row(
            children: [
              number(mine, friend, Alignment.centerLeft),
              Flexible(
                flex: 2,
                child: Center(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
              number(friend, mine, Alignment.centerRight),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              bar(mine, scheme.primary, Alignment.centerRight),
              const SizedBox(width: 4),
              bar(friend, scheme.secondary, Alignment.centerLeft),
            ],
          ),
        ],
      ),
    );
  }
}
