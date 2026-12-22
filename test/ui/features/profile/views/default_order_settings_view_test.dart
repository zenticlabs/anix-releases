import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/default_order_settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picks a list default among that list\'s orders', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final vm = (await tester.runAsync(myListWithThreeEntries))!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.6),
          ),
          child: DefaultOrderSettingsView(viewModel: vm),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Remaining'), findsOneWidget); // Paused's default

    await tester.tap(find.text('Remaining'));
    await tester.pumpAndSettle();
    // Paused offers no score order (Completed's field shows the one).
    expect(
      find.text('Score'),
      findsNWidgets(2),
    ); // All's value + Completed's row
    await tester.tap(find.text('Updated').last);
    await tester.pumpAndSettle();
    expect(vm.defaultSortFor(MediaListStatus.paused), ListSortOption.updated);
  });
}
