import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/views/discover_browse_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/my_list_samples.dart';

void main() {
  testWidgets('its color follows the type picked in the filters', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final list = (await tester.runAsync(() => myListOf(const [])))!.vm;
    final vm = DiscoverBrowseViewModel(
      mediaRepository: FakeMediaRepository(),
      kind: DiscoverBrowseKind.trending,
      type: MediaType.anime,
    );
    addTearDown(vm.dispose);
    final theme = AppTheme.dark;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: DiscoverBrowseView(viewModel: vm, myListViewModel: list),
      ),
    );
    Color accent() =>
        Theme.of(tester.element(find.byType(TextField))).colorScheme.primary;
    expect(accent(), theme.colorScheme.primary);

    await tester.enterText(find.byType(TextField), 'berserk');
    vm.applyFilter(vm.filter.copyWith(type: MediaType.manga));
    await tester.pumpAndSettle();
    expect(accent(), theme.colorScheme.secondary);
    expect(find.text('berserk'), findsOneWidget);
  });
}
