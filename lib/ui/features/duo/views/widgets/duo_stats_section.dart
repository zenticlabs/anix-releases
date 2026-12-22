import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/duo_stats.dart';
import 'package:anix/ui/core/widgets/radar_chart.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_disagreements_card.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_numbers_card.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_scores_card.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_taste_card.dart';
import 'package:flutter/material.dart';

/// The Duo "Stats" tab, as a sliver: both people's numbers, genres, scores and
/// biggest disagreements. The primary color is always "you", the secondary the
/// other person.
class DuoStatsSection extends StatefulWidget {
  const DuoStatsSection({
    super.key,
    required this.comparison,
    required this.type,
    required this.onOpenMedia,
  });

  final DuoComparison comparison;
  final MediaType type;
  final ValueChanged<Media> onOpenMedia;

  @override
  State<DuoStatsSection> createState() => _DuoStatsSectionState();
}

class _DuoStatsSectionState extends State<DuoStatsSection> {
  late DuoStats _stats = DuoStats.of(widget.comparison, widget.type);

  @override
  void didUpdateWidget(DuoStatsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.comparison != widget.comparison ||
        oldWidget.type != widget.type) {
      _stats = DuoStats.of(widget.comparison, widget.type);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comparison = widget.comparison;
    final cards = [
      DuoNumbersCard(comparison: comparison, stats: _stats, type: widget.type),
      if (comparison.genreShares.length >= RadarChart.minAxes)
        DuoTasteCard(comparison: comparison),
      if (_stats.scores.isNotEmpty)
        DuoScoresCard(stats: _stats, friendName: comparison.friend.name),
      if (_stats.disagreements.isNotEmpty)
        DuoDisagreementsCard(
          items: _stats.disagreements,
          friendName: comparison.friend.name,
          onOpenMedia: widget.onOpenMedia,
        ),
    ];
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList.separated(
        itemCount: cards.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => cards[index],
      ),
    );
  }
}
