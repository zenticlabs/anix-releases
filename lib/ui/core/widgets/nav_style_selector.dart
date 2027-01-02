import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/look_tile.dart';
import 'package:flutter/material.dart';

/// How the bottom bar stands, each way as a small drawing of it.
class NavStyleSelector extends StatelessWidget {
  const NavStyleSelector({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final AppNavStyle selected;
  final ValueChanged<AppNavStyle> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      for (final style in AppNavStyle.values)
        Expanded(
          child: LookTile(
            label: style.label(context.l10n),
            isSelected: style == selected,
            onTap: () => onSelect(style),
            drawing: SizedBox(
              height: 64,
              width: double.infinity,
              child: _Drawing(style: style),
            ),
          ),
        ),
    ],
  );
}

/// Rows of a list, under a capsule or ending above the dots of the bar.
class _Drawing extends StatelessWidget {
  const _Drawing({required this.style});

  final AppNavStyle style;

  @override
  Widget build(BuildContext context) {
    final isFloating = style == AppNavStyle.floating;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned.fill(
          bottom: isFloating ? 0 : 20,
          child: Column(
            spacing: 5,
            children: [
              for (var i = 0; i < (isFloating ? 3 : 2); i++)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppTheme.textMuted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
            ],
          ),
        ),
        Container(
          margin: EdgeInsets.only(bottom: isFloating ? 5 : 0),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: ShapeDecoration(
            color: isFloating ? AppTheme.surfaceCard : null,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 7,
            children: [
              for (var i = 0; i < 4; i++)
                Container(
                  width: i == 0 ? 20 : 6,
                  height: 6,
                  decoration: ShapeDecoration(
                    color: i == 0 ? AppTheme.textPrimary : AppTheme.textMuted,
                    shape: const StadiumBorder(),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
