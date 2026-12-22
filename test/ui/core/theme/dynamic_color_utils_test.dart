import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('DynamicColorUtils parses valid hex and adapts for dark surfaces', () {
    final parsed = DynamicColorUtils.parseHex('#9D4EDD');
    expect(parsed, const Color(0xFF9D4EDD));
    expect(DynamicColorUtils.parseHex('invalid'), isNull);

    final adapted = DynamicColorUtils.vibrantOnDark(const Color(0xFF1A0033));
    expect(adapted.computeLuminance(), greaterThan(0.05));

    const fallback = Color(0xFF3DB4F2);
    expect(DynamicColorUtils.vibrantOnDark(const Color(0xFFFFFFFF)), fallback);
  });

  test(
    'DynamicColorUtils.vibrantOnDark treats near-black and near-white tints as neutral',
    () {
      const fallback = Color(0xFF3DB4F2);
      // Very dark tinted hex (#0F1418) has saturation ~0.23 but lightness ~0.08.
      final darkTinted = DynamicColorUtils.parseHex('#0F1418')!;
      expect(DynamicColorUtils.vibrantOnDark(darkTinted), fallback);

      // Near-white tinted hex (#F5FAFF)
      final lightTinted = DynamicColorUtils.parseHex('#F5FAFF')!;
      expect(DynamicColorUtils.vibrantOnDark(lightTinted), fallback);

      // Genuine mid-tone chromatic color is preserved & adapted.
      final vibrant = DynamicColorUtils.parseHex('#E4572E')!;
      expect(DynamicColorUtils.vibrantOnDark(vibrant), isNot(fallback));
    },
  );
}
