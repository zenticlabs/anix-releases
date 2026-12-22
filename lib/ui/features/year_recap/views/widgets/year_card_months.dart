import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_card_shared.dart';
import 'package:flutter/material.dart';

/// A calendar of covers: the best title finished in each month.
class YearCardMonths extends StatelessWidget {
  const YearCardMonths({super.key, required this.recap, required this.profile});

  final YearRecap recap;
  final UserProfile profile;

  static const double _cover = 212;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppTheme.brandCream)),
        Positioned(
          left: yearCardSide,
          right: yearCardSide,
          top: 150,
          child: YearCardPerson(profile: profile),
        ),
        Positioned(
          left: yearCardSide - 4,
          right: yearCardSide,
          top: 278,
          height: 150,
          child: ShareCardLine(
            l10n.yearCardCovers('${recap.year}'),
            style: shareCardTitle(128),
          ),
        ),
        for (final (i, month) in recap.months.indexed)
          Positioned(
            left: yearCardSide + (i % 4) * 243,
            top: 474 + (i ~/ 4) * 376,
            width: _cover,
            child: _Month(name: yearCardMonth(context, i + 1), month: month),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: 1620,
          bottom: 0,
          child: YearCardFooter(
            isDark: false,
            stats: [
              (
                figure: '${recap.count}',
                label: l10n.yearCardTitles(recap.count),
              ),
              ...yearCardStats(context, recap),
            ],
          ),
        ),
      ],
    );
  }
}

class _Month extends StatelessWidget {
  const _Month({required this.name, required this.month});

  final String name;
  final YearMonth month;

  @override
  Widget build(BuildContext context) {
    const cover = YearCardMonths._cover;
    final best = month.best;
    final faded = AppTheme.brandInk.withValues(alpha: 0.45);
    return Column(
      children: [
        if (best != null)
          ShareCardCover(media: best, width: cover, edge: 6)
        else
          Container(
            width: cover,
            height: cover * ShareCardCover.heightRatio,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                AppTheme.brandInk.withValues(alpha: 0.07),
                AppTheme.brandCream,
              ),
              borderRadius: BorderRadius.circular(cover * 0.1),
            ),
          ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  style: shareCardTitle(
                    36,
                    color: best == null ? faded : AppTheme.brandInk,
                  ),
                ),
              ),
              if (month.count > 0)
                Text('${month.count}', style: shareCardTitle(36)),
            ],
          ),
        ),
      ],
    );
  }
}
