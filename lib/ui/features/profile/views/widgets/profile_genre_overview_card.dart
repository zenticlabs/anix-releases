import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProfileGenreOverviewCard extends StatefulWidget {
  const ProfileGenreOverviewCard({
    super.key,
    required this.genres,
    this.totalMediaCount,
    this.onTapSeeAll,
  });

  final List<GenreStat> genres;
  final int? totalMediaCount;
  final VoidCallback? onTapSeeAll;

  static const List<Color> palette = [
    Color(0xFF38BDF8),
    Color(0xFF4ADE80),
    Color(0xFFA855F7),
    Color(0xFFF59E0B),
    Color(0xFFF472B6),
  ];

  @override
  State<ProfileGenreOverviewCard> createState() =>
      _ProfileGenreOverviewCardState();
}

class _ProfileGenreOverviewCardState extends State<ProfileGenreOverviewCard> {
  int _selectedIndex = 0;

  void _selectGenre(int index) {
    if (_selectedIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final top = widget.genres.take(5).toList();
    if (top.isEmpty) return const SizedBox.shrink();

    final selectedIndex = _selectedIndex.clamp(0, top.length - 1);
    final selected = top[selectedIndex];
    final denominator =
        (widget.totalMediaCount != null && widget.totalMediaCount! > 0)
        ? widget.totalMediaCount!
        : top.fold<int>(0, (sum, g) => sum + g.count).clamp(1, 1000000);

    return SolidBlock(
      header: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.topGenres,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          if (widget.onTapSeeAll != null)
            GestureDetector(
              onTap: widget.onTapSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.l10n.viewStats,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Icon(
                    AppIcons.chevronRight,
                    size: 16,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ],
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 9,
              child: Row(
                children: [
                  for (var i = 0; i < top.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: top[i].count.clamp(1, 100000),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _selectGenre(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          color: ProfileGenreOverviewCard
                              .palette[i %
                                  ProfileGenreOverviewCard.palette.length]
                              .withValues(alpha: i == selectedIndex ? 1 : 0.42),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 11),
          Wrap(
            spacing: 12,
            runSpacing: 7,
            children: [
              for (var i = 0; i < top.length; i++)
                Builder(
                  builder: (_) {
                    final g = top[i];
                    final isSelected = i == selectedIndex;
                    final color = ProfileGenreOverviewCard
                        .palette[i % ProfileGenreOverviewCard.palette.length];
                    final pct = ((g.count / denominator) * 100).round().clamp(
                      1,
                      100,
                    );
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _selectGenre(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color.withValues(
                                  alpha: isSelected ? 1.0 : 0.55,
                                ),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              g.genre,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$pct%',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected ? color : AppTheme.textMuted,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                    children: [
                      TextSpan(
                        text: selected.count == 1
                            ? context.l10n.oneTitleIn
                            : context.l10n.titlesIn(selected.count),
                      ),
                      TextSpan(
                        text: selected.genre,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (selected.meanScore > 0) ...[
                const SizedBox(width: 10),
                AppScoreBadge(
                  score100: selected.meanScore,
                  displayText: ScoreScale.text(selected.meanScore),
                  slashDenominator: ScoreScale.denominator,
                  contextType: AppScoreContext.table,
                  fontSize: 11.5,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
