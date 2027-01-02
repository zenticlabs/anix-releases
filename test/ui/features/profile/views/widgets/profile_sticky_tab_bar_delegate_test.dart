import 'package:anix/ui/features/profile/views/widgets/profile_sticky_tab_bar_delegate.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ProfileStickyTabBarDelegate.shouldRebuild compares tab labels', () {
    final pinned = ValueNotifier(false);
    addTearDown(pinned.dispose);
    ProfileStickyTabBarDelegate bar(List<String> tabs) =>
        ProfileStickyTabBarDelegate(
          tabs: tabs,
          selectedIndex: 0,
          onSelect: (_) {},
          extent: 52,
          solidBackground: pinned,
          topInset: 0,
        );
    final before = bar(['Overview', 'Activity (5)']);
    final after = bar(['Overview', 'Activity (6)']);

    expect(after.shouldRebuild(before), isTrue);
    expect(bar(['Overview', 'Activity (6)']).shouldRebuild(after), isFalse);
  });
}
