import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:flutter/material.dart';

/// A field of the list's filters: its name over what is picked,
/// both in one box. A tap opens its page; once in use, its value takes a color
/// and its arrow gives place to the way out ([onClear]).
class MyListFilterField extends StatelessWidget {
  const MyListFilterField({
    super.key,
    required this.label,
    required this.value,
    required this.onOpen,
    this.more = 0,
    this.onClear,
    this.isExclusion = false,
    this.clearLabel,
    this.color,
  });

  final String label;
  final String value;

  /// How many more are picked besides [value].
  final int more;

  /// Null when there is nothing to pick: the box only says what there is.
  final VoidCallback? onOpen;
  final VoidCallback? onClear;

  /// Whether all that is picked is what to leave out.
  final bool isExclusion;

  /// What [onClear] does, when it isn't taking a filter out.
  final String? clearLabel;

  /// Of the value, when it isn't a filter's.
  final Color? color;

  static final radius = BorderRadius.circular(20);
  static const double _arrowSize = 18;

  /// What a value takes from the width of its box besides itself.
  static const double extraWidth = 16 + 8 + _arrowSize + 14;
  static const TextStyle labelStyle = TextStyle(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: HorizonColors.textSoft,
  );
  static const TextStyle valueStyle = TextStyle(
    fontSize: 16,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    color: HorizonColors.text,
  );

  static double heightOf(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return math.max(66, (scaler.scale(13) + scaler.scale(16)) * 1.3 + 26);
  }

  @override
  Widget build(BuildContext context) {
    final height = heightOf(context);
    final onClear = this.onClear;
    return Material(
      color: HorizonColors.control,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            Expanded(child: _opener()),
            if (onClear != null)
              IconButton(
                onPressed: onClear,
                tooltip: clearLabel ?? context.l10n.removeFilter(label),
                constraints: BoxConstraints.tightFor(width: 44, height: height),
                icon: const MyListIcon(
                  MyListGlyph.close,
                  size: 20,
                  color: HorizonColors.textSoft,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _opener() {
    final hasArrow = onOpen != null && onClear == null;
    return Semantics(
      button: onOpen != null,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.only(left: 16, right: hasArrow ? 14 : 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle,
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: valueStyle.copyWith(color: _valueColor),
                          ),
                        ),
                        if (more > 0)
                          Text(
                            ' +$more',
                            style: valueStyle.copyWith(color: _valueColor),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (hasArrow) ...[
                const SizedBox(width: 8),
                const Icon(
                  AppIcons.chevronDown,
                  size: _arrowSize,
                  color: HorizonColors.textDim,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color get _valueColor {
    if (color case final color?) return color;
    if (onClear != null) {
      return isExclusion ? HorizonColors.finish : HorizonColors.accent;
    }
    return onOpen == null ? HorizonColors.textDim : HorizonColors.text;
  }
}
