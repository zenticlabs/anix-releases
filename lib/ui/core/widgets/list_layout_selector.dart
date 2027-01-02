import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/look_tile.dart';
import 'package:flutter/material.dart';

/// How My List shows its titles, each way as a small drawing of it.
class ListLayoutSelector extends StatelessWidget {
  const ListLayoutSelector({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final ListViewMode selected;
  final ValueChanged<ListViewMode> onSelect;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final mode in ListViewMode.values)
          Expanded(
            child: LookTile(
              label: mode.label(context.l10n),
              isSelected: mode == selected,
              onTap: () => onSelect(mode),
              drawing: SizedBox(height: 92, child: _Drawing(mode: mode)),
            ),
          ),
      ],
    ),
  );
}

/// Two big cards, four low ones, or covers.
class _Drawing extends StatelessWidget {
  const _Drawing({required this.mode});

  final ListViewMode mode;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 5,
    children: switch (mode) {
      ListViewMode.list => [
        for (final width in [0.8, 0.6])
          Expanded(child: _card(coverWidth: 28, lines: [0.4, width, 0.5])),
      ],
      ListViewMode.compact => [
        for (final width in [0.8, 0.6, 0.7, 0.5])
          Expanded(child: _card(coverWidth: 14, lines: [width])),
      ],
      ListViewMode.grid => [
        for (var row = 0; row < 2; row++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 5,
              children: [for (var i = 0; i < 3; i++) Expanded(child: _cover())],
            ),
          ),
      ],
    },
  );

  Widget _cover({double? width}) => Container(
    width: width,
    decoration: BoxDecoration(
      color: AppTheme.textMuted.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(4),
    ),
  );

  Widget _card({required double coverWidth, required List<double> lines}) =>
      Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cover(width: coverWidth),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 5,
                children: [
                  for (final line in lines)
                    FractionallySizedBox(
                      widthFactor: line,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.textMuted.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
}
