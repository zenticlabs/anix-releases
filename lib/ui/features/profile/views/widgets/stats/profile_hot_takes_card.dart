import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/profile_stats_analytics.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_controls.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

/// Titles whose score is far from the AniList average: liked more than most
/// people ([lovedMore]) or less ([likedLess]).
class ProfileHotTakesCard extends StatefulWidget {
  const ProfileHotTakesCard({
    super.key,
    required this.lovedMore,
    required this.likedLess,
    this.ownerName,
    this.onTapMedia,
  });

  final List<HotTakeEntry> lovedMore;
  final List<HotTakeEntry> likedLess;

  /// Whose profile it is; null on the signed-in user's own.
  final String? ownerName;
  final ValueChanged<Media>? onTapMedia;

  @override
  State<ProfileHotTakesCard> createState() => _ProfileHotTakesCardState();
}

class _ProfileHotTakesCardState extends State<ProfileHotTakesCard> {
  bool _wantsLikedLess = false;
  bool _showAll = false;

  static const int _initialCount = 3;

  @override
  Widget build(BuildContext context) {
    final hasBoth = widget.lovedMore.isNotEmpty && widget.likedLess.isNotEmpty;
    final likedLess = hasBoth ? _wantsLikedLess : widget.lovedMore.isEmpty;
    final items = likedLess ? widget.likedLess : widget.lovedMore;
    if (items.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final owner = widget.ownerName;
    final tabs = [
      if (widget.lovedMore.isNotEmpty)
        UnderlineTab(owner == null ? l10n.iLikedMore : l10n.statsLikedMore),
      if (widget.likedLess.isNotEmpty)
        UnderlineTab(owner == null ? l10n.mostLikedMore : l10n.statsLikedLess),
    ];

    return SolidBlock(
      header: StatsBlockHeader(
        title: owner == null
            ? l10n.statsYouVsMost
            : l10n.statsNameVsMost(owner),
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnderlineTabs(
            tabs: tabs,
            selectedIndex: hasBoth && likedLess ? 1 : 0,
            onSelect: (index) => setState(() {
              _wantsLikedLess = index == 1;
              _showAll = false;
            }),
          ),
          const SizedBox(height: 4),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in _showAll ? items : items.take(_initialCount))
                  _HotTakeRow(
                    item: item,
                    isOwn: owner == null,
                    onTap: widget.onTapMedia == null
                        ? null
                        : () => widget.onTapMedia!(item.entry.media),
                  ),
                if (items.length > _initialCount)
                  StatsShowMoreButton(
                    expanded: _showAll,
                    hiddenCount: items.length - _initialCount,
                    onTap: () => setState(() => _showAll = !_showAll),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HotTakeRow extends StatelessWidget {
  const _HotTakeRow({
    required this.item,
    required this.isOwn,
    required this.onTap,
  });

  final HotTakeEntry item;
  final bool isOwn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = item.entry.media;
    final score = ScoreScale.text(item.userScore100);
    final average = ScoreScale.text(item.communityScore100);
    final sign = item.delta >= 0 ? '+' : '−';
    final gap = ScoreScale.text(item.delta.abs());

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              width: 46,
              height: 64,
              borderRadius: 8,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.title.userPreferred,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${isOwn ? l10n.youScore(score) : '${l10n.score} $score'} · ${l10n.avgScore(average)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 48,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  '$sign$gap',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    // The list's "completed" green and "dropped" red.
                    color: statsStatusColorForApi(
                      item.delta >= 0 ? 'COMPLETED' : 'DROPPED',
                      Theme.of(context).colorScheme,
                    ),
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
