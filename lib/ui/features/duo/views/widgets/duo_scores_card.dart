import 'dart:math' as math;

import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/chart_readout.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// How each person spreads their scores, as shares so that a longer list
/// doesn't win every bar, and which of the two is stricter.
class DuoScoresCard extends StatefulWidget {
  const DuoScoresCard({
    super.key,
    required this.stats,
    required this.friendName,
  });

  /// With [DuoStats.scores].
  final DuoStats stats;
  final String friendName;

  @override
  State<DuoScoresCard> createState() => _DuoScoresCardState();
}

class _DuoScoresCardState extends State<DuoScoresCard> {
  /// The tapped score; until then, the most common one.
  int? _selectedScore;

  static const double _barsHeight = 92;

  String? _verdict(AppLocalizations l10n) {
    final mine = widget.stats.mine.meanScore;
    final friend = widget.stats.friend.meanScore;
    if (mine <= 0 || friend <= 0) return null;
    final name = widget.friendName;
    final mineText = ScoreScale.text(mine);
    final friendText = ScoreScale.text(friend);
    if ((mine - friend).abs() < 2) {
      return l10n.duoSimilarStrictness(mineText, name, friendText);
    }
    return mine < friend
        ? l10n.duoYouStricter(mineText, name, friendText)
        : l10n.duoNameStricter(name, friendText, mineText);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final scores = widget.stats.scores;
    final top = scores.fold<double>(
      0.01,
      (m, s) => math.max(m, math.max(s.mine, s.friend)),
    );
    final selected = scores.firstWhere(
      (s) => s.score == _selectedScore,
      orElse: () => scores.reduce(
        (a, b) => b.mine + b.friend > a.mine + a.friend ? b : a,
      ),
    );
    final verdict = _verdict(l10n);

    return SolidBlock(
      header: StatsBlockHeader(title: l10n.duoScoresTitle),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (verdict != null) ...[
            Text(
              verdict,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              for (final share in scores)
                Expanded(
                  child: _ScoreColumn(
                    share: share,
                    top: top,
                    selected: share.score == selected.score,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedScore = share.score);
                    },
                  ),
                ),
            ],
          ),
          ChartReadout(
            title: l10n.duoScoreName(selected.score),
            note: l10n.duoScoresCaption,
            values: [
              (
                text: '${(selected.mine * 100).round()}%',
                label: null,
                color: scheme.primary,
              ),
              (
                text: '${(selected.friend * 100).round()}%',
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

class _ScoreColumn extends StatelessWidget {
  const _ScoreColumn({
    required this.share,
    required this.top,
    required this.selected,
    required this.onTap,
  });

  final DuoScoreShare share;
  final double top;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget bar(double value, Color color) => Flexible(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 10),
        height: math.max(3, value / top * _DuoScoresCardState._barsHeight),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          padding: const EdgeInsets.fromLTRB(3, 6, 3, 5),
          decoration: BoxDecoration(
            color: selected ? AppTheme.borderSubtle : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              SizedBox(
                height: _DuoScoresCardState._barsHeight,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    bar(share.mine, scheme.primary),
                    const SizedBox(width: 2),
                    bar(share.friend, scheme.secondary),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${share.score}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
