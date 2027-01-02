import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/pick_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A choice in the filters of the list. Color says what is chosen
/// and nothing else: blue what is wanted, orange what is left out.
class MyListPickRow extends StatelessWidget {
  /// One of several that can be marked together ([mark]).
  const MyListPickRow({
    super.key,
    required this.label,
    required this.mark,
    required this.onTap,
    this.count,
  }) : icon = null,
       isOnly = false;

  /// The only one its page can have: marked by a pill, with an [icon] of its
  /// own or, without one, the mark.
  const MyListPickRow.only({
    super.key,
    required this.label,
    required bool isPicked,
    required this.onTap,
    this.icon,
    this.count,
  }) : mark = isPicked ? PickMark.picked : PickMark.none,
       isOnly = true;

  final String label;
  final PickMark mark;
  final bool isOnly;
  final IconData? icon;
  final int? count;

  /// Null when it can't be picked.
  final VoidCallback? onTap;

  static const double _minHeight = 50;
  static final _shape = BorderRadius.circular(_minHeight / 2);

  @override
  Widget build(BuildContext context) {
    final isPicked = mark == PickMark.picked;
    final isOut = mark == PickMark.excluded;
    final onTap = this.onTap;
    return Semantics(
      button: true,
      selected: isPicked,
      enabled: onTap != null,
      hint: isOut ? context.l10n.withoutGenre(label) : null,
      child: Material(
        color: isPicked && isOnly
            ? HorizonColors.accent.withValues(alpha: 0.14)
            : Colors.transparent,
        borderRadius: _shape,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
          borderRadius: _shape,
          child: Opacity(
            opacity: onTap == null ? 0.4 : 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isOnly ? 16 : 4,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 20,
                        color: isPicked
                            ? HorizonColors.accent
                            : HorizonColors.textDim,
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: _name(isPicked: isPicked, isOut: isOut),
                    ),
                    if (count case final count?) ...[
                      const SizedBox(width: 12),
                      Text(
                        '$count',
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: HorizonColors.textDim,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                    ],
                    if (icon == null) ...[
                      const SizedBox(width: 12),
                      _markIcon(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _name({required bool isPicked, required bool isOut}) => Text(
    label,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 16,
      letterSpacing: 0,
      fontWeight: isPicked ? FontWeight.w600 : FontWeight.w500,
      color: isPicked
          ? HorizonColors.text
          : isOut
          ? HorizonColors.textDim
          : HorizonColors.textSoft,
      decoration: isOut ? TextDecoration.lineThrough : null,
      decorationColor: HorizonColors.textDim,
    ),
  );

  Widget _markIcon() => Icon(
    switch (mark) {
      PickMark.picked => AppIcons.radioOn,
      PickMark.excluded => AppIcons.minusCircleFilled,
      PickMark.none => AppIcons.radioOff2,
    },
    size: 20,
    color: switch (mark) {
      PickMark.picked => HorizonColors.accent,
      PickMark.excluded => HorizonColors.finish,
      PickMark.none => HorizonColors.textDim,
    },
  );
}
