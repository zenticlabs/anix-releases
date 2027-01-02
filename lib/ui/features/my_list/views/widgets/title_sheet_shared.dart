import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_filter_field.dart';
import 'package:flutter/material.dart';

/// The number a block of the title's sheet is about.
const TextStyle titleSheetNumber = TextStyle(
  fontSize: 24,
  height: 1.25,
  fontWeight: FontWeight.w800,
  letterSpacing: 0,
  color: HorizonColors.text,
  fontFeatures: AppTheme.tabularFigures,
);

/// Two things side by side no longer fit.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

/// A box of the title's sheet: a number, what it means under it, and its
/// control at the right.
class TitleSheetBlock extends StatelessWidget {
  const TitleSheetBlock({
    super.key,
    required this.value,
    required this.meaning,
    required this.control,
    this.onTapValue,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  final Widget value;
  final String meaning;
  final Widget control;

  /// To type it.
  final VoidCallback? onTapValue;
  final EdgeInsets padding;

  static const double minHeight = 84;

  @override
  Widget build(BuildContext context) => Material(
    color: HorizonColors.control,
    borderRadius: MyListFilterField.radius,
    clipBehavior: Clip.antiAlias,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTapValue,
              child: Container(
                constraints: const BoxConstraints(minHeight: minHeight),
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.fromLTRB(padding.left, 10, 8, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(fit: BoxFit.scaleDown, child: value),
                    Text(
                      meaning,
                      // In large text a name takes one more.
                      maxLines: isLargeText(context) ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: MyListFilterField.labelStyle,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(right: padding.right),
            child: control,
          ),
        ],
      ),
    ),
  );
}

/// A row that opens another page of the title's sheet.
class TitleSheetLink extends StatelessWidget {
  const TitleSheetLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: HorizonColors.control,
    borderRadius: MyListFilterField.radius,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.fromLTRB(16, 8, 14, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: HorizonColors.text,
                ),
              ),
            ),
            const Icon(
              AppIcons.chevronRight,
              size: 18,
              color: HorizonColors.textDim,
            ),
          ],
        ),
      ),
    ),
  );
}

/// The viewer's score in their system: a face, or a number.
class TitleScoreValue extends StatelessWidget {
  const TitleScoreValue(this.score, {super.key, required this.style});

  final double score;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    if (ScoreScale.format != 'POINT_3') {
      return Text(formatOwnScore(score), style: style);
    }
    return Icon(
      switch (score.round()) {
        1 => AppIcons.sad,
        2 => AppIcons.neutral,
        _ => AppIcons.happy,
      },
      size: MediaQuery.textScalerOf(context).scale(style.fontSize!) * 1.2,
      color: HorizonColors.star,
      semanticLabel: context.l10n.score,
    );
  }
}

/// A title in a few words: without what comes after a colon, nor its season.
String shortTitle(Media media) {
  final whole = media.title.userPreferred;
  final short = whole
      .split(': ')
      .first
      .replaceFirst(RegExp(r' Season \d+$'), '');
  return short.length < 3 ? whole : short;
}
