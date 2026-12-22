import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProfileStickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  const ProfileStickyTabBarDelegate({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
    this.extent = 44,
    this.solidBackground,
    this.topInset = 0,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final double extent;

  /// True once the bar is pinned over content; null keeps it always solid.
  final ValueListenable<bool>? solidBackground;

  /// Status bar height when the list scrolls under it (no SafeArea): the
  /// pinned bar then covers it.
  final double topInset;

  @override
  double get minExtent => extent + topInset;

  @override
  double get maxExtent => extent + topInset;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    // Centered pills; the current one is light, like a selected chip.
    final bar = Padding(
      padding: EdgeInsets.fromLTRB(16, topInset + 4, 16, 4),
      // Shrinks as a whole at big text sizes instead of cutting a label.
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < tabs.length; index++) ...[
                if (index > 0) const SizedBox(width: 8),
                PillTab(
                  label: tabs[index],
                  active: index == selectedIndex,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelect(index);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final solid = solidBackground;
    return RepaintBoundary(
      child: solid == null
          ? ColoredBox(color: AppTheme.amoledBlack, child: bar)
          : ValueListenableBuilder<bool>(
              valueListenable: solid,
              builder: (_, pinned, child) => ColoredBox(
                color: pinned ? AppTheme.amoledBlack : Colors.transparent,
                child: child,
              ),
              child: bar,
            ),
    );
  }

  @override
  bool shouldRebuild(covariant ProfileStickyTabBarDelegate oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.extent != extent ||
        oldDelegate.solidBackground != solidBackground ||
        oldDelegate.topInset != topInset ||
        !listEquals(oldDelegate.tabs, tabs);
  }
}
