import 'package:anix/ui/features/profile/views/widgets/profile_sticky_tab_bar_delegate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('ProfileStickyTabBarDelegate.shouldRebuild compares tab labels', () {
    final d1 = ProfileStickyTabBarDelegate(
      tabs: const ['Overview', 'Activity (5)'],
      selectedIndex: 0,
      onSelect: (_) {},
    );
    final d2 = ProfileStickyTabBarDelegate(
      tabs: const ['Overview', 'Activity (6)'],
      selectedIndex: 0,
      onSelect: (_) {},
    );
    final d3 = ProfileStickyTabBarDelegate(
      tabs: const ['Overview', 'Activity (6)'],
      selectedIndex: 0,
      onSelect: (_) {},
    );

    expect(d2.shouldRebuild(d1), isTrue);
    expect(d3.shouldRebuild(d2), isFalse);
  });
}
