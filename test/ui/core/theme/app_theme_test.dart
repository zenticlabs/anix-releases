import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'AppTheme switchTheme ensures clear OFF-state contrast across all presets',
    () {
      for (final preset in AppAccentPreset.values) {
        final theme = AppTheme.build(preset: preset);
        final sw = theme.switchTheme;
        final unselectedThumb = sw.thumbColor?.resolve({});
        final unselectedTrack = sw.trackColor?.resolve({});
        final unselectedOutline = sw.trackOutlineColor?.resolve({});

        expect(unselectedThumb, isNotNull);
        expect(unselectedTrack, isNotNull);
        expect(unselectedOutline, isNotNull);
        expect(unselectedThumb, isNot(equals(unselectedTrack)));
        expect(
          unselectedThumb!.computeLuminance(),
          greaterThan(unselectedTrack!.computeLuminance() + 0.35),
        );
        expect(unselectedOutline!.a, equals(1.0));
      }
    },
  );
}
