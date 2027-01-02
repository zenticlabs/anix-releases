import 'dart:math' as math;

import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:flutter/material.dart';

/// The name of a part of All and how many titles it has; a tap opens that list.
/// Without a [count], of a series over its titles.
class MyListPartHeading extends StatelessWidget {
  const MyListPartHeading({
    super.key,
    required this.label,
    this.count,
    required this.isFirst,
    required this.onTap,
  });

  final String label;
  final int? count;
  final bool isFirst;
  final VoidCallback onTap;

  static const _style = TextStyle(
    fontSize: 13.5,
    height: 1.35,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.25,
    color: HorizonColors.textSoft,
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: isFirst ? 0 : 10, bottom: 2),
    child: Semantics(
      header: true,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: math.max(
            44,
            MediaQuery.textScalerOf(context).scale(18.5) + 16,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: _style.copyWith(color: HorizonColors.textDim),
                  ),
                ],
                const SizedBox(width: 4),
                const Icon(
                  AppIcons.chevronRight,
                  size: 14,
                  color: HorizonColors.textDim,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
