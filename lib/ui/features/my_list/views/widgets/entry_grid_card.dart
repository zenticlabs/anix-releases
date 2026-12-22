import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/balanced_text.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_grid_cover.dart';
import 'package:flutter/material.dart';

/// A list entry in the grid: its cover and, under it, the title.
class EntryGridCard extends StatelessWidget {
  const EntryGridCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onLongPress,
  });

  final MediaListEntry entry;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  static const int _columns = 3;
  static const double _gap = 10;
  static const double _sideMargin = 16;
  static const double _titleGap = 8;
  static const _titleStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.22,
    color: AppTheme.textPrimary,
  );

  /// Rows as tall as a cover and two lines of title, in a grid with
  /// [_sideMargin] at each side of the screen.
  static SliverGridDelegate gridDelegate(BuildContext context) {
    final width =
        (MediaQuery.sizeOf(context).width -
            _sideMargin * 2 -
            _gap * (_columns - 1)) /
        _columns;
    final line =
        MediaQuery.textScalerOf(context).scale(_titleStyle.fontSize!) *
        _titleStyle.height!;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _columns,
      crossAxisSpacing: _gap,
      mainAxisSpacing: 18,
      mainAxisExtent:
          (width / EntryGridCover.aspectRatio + _titleGap + line * 2)
              .ceilToDouble() +
          1,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EntryGridCover(entry: entry, radius: 14),
          const SizedBox(height: _titleGap),
          BalancedText(
            entry.media.title.userPreferred,
            style: _titleStyle,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}
