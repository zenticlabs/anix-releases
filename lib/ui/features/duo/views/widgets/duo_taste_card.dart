import 'dart:math' as math;

import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/radar_chart.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_person.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The two lists' genres as overlapping shapes: where they cover each other,
/// the tastes match. Needs [RadarChart.minAxes] of
/// [DuoComparison.genreShares].
class DuoTasteCard extends StatefulWidget {
  const DuoTasteCard({super.key, required this.comparison});

  final DuoComparison comparison;

  @override
  State<DuoTasteCard> createState() => _DuoTasteCardState();
}

class _DuoTasteCardState extends State<DuoTasteCard> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final comparison = widget.comparison;
    final shares = comparison.genreShares;
    final selected = _selected.clamp(0, shares.length - 1);
    final share = shares[selected];
    final top = shares.fold<double>(
      0.01,
      (m, s) => math.max(m, math.max(s.mine, s.friend)),
    );
    final gap = share.mine - share.friend;
    final friendName = comparison.friend.name;

    return SolidBlock(
      header: StatsBlockHeader(title: l10n.duoTasteTitle),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.duoTasteCaption,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textSecondary,
            ),
          ),
          RadarChart(
            firstColor: scheme.primary,
            secondColor: scheme.secondary,
            selectedIndex: selected,
            onSelect: (index) {
              HapticFeedback.selectionClick();
              setState(() => _selected = index);
            },
            axes: [
              for (final s in shares)
                (
                  label: s.genre,
                  caption: null,
                  first: s.mine / top,
                  second: s.friend / top,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 6,
            children: [
              DuoPerson(
                name: l10n.you,
                avatarUrl: comparison.me.avatarUrl,
                color: scheme.primary,
              ),
              DuoPerson(
                name: friendName,
                avatarUrl: comparison.friend.avatarUrl,
                color: scheme.secondary,
              ),
            ],
          ),
          ChartReadout(
            title: share.genre,
            note: gap.abs() < 0.1
                ? l10n.duoTasteSimilar
                : gap > 0
                ? l10n.duoTasteMoreYours
                : l10n.duoTasteMoreTheirs(friendName),
            values: [
              (
                text: '${(share.mine * 100).round()}%',
                label: null,
                color: scheme.primary,
              ),
              (
                text: '${(share.friend * 100).round()}%',
                label: null,
                color: scheme.secondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
