import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/pill_tab_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ProfileStickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  const ProfileStickyTabBarDelegate({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
    required this.extent,
    required this.solidBackground,
    required this.topInset,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final double extent;

  /// True once the bar is pinned over content.
  final ValueListenable<bool> solidBackground;

  /// Status bar height: the list scrolls under it, so the pinned bar covers it.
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
    return RepaintBoundary(
      child: ValueListenableBuilder<bool>(
        valueListenable: solidBackground,
        builder: (_, pinned, child) => ColoredBox(
          color: pinned ? AppTheme.amoledBlack : Colors.transparent,
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, topInset + 4, 16, 4),
          child: PillTabBar(
            tabs: tabs,
            selectedIndex: selectedIndex,
            onSelect: onSelect,
          ),
        ),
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
