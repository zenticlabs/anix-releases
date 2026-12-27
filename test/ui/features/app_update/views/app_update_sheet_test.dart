import 'package:anix/data/repositories/app_update_repository.dart';
import 'package:anix/domain/models/app_update.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/app_update/views/app_update_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_app_update_service.dart';
import '../../../../helpers/pump.dart';

void main() {
  late FakeAppUpdateService service;
  late AppUpdateViewModel vm;

  setUp(() async {
    service = FakeAppUpdateService()
      ..latest = sampleUpdate(
        notes: {'en': 'Added\n\n${'• A new thing to see\n' * 30}'},
      );
    vm = AppUpdateViewModel(repository: AppUpdateRepository(service: service));
    await vm.check();
  });

  tearDown(() => vm.dispose());

  Future<void> pumpSheet(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: textScale,
        child: AppUpdateSheet(viewModel: vm),
      ),
    );
  }

  testWidgets('offers the update and survives large text', (tester) async {
    await pumpSheet(tester, textScale: 1.6);
    expect(tester.takeException(), isNull);
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
  });

  testWidgets('a failed download says so and can be tried again', (
    tester,
  ) async {
    await pumpSheet(tester);
    service.installError = const AppUpdateException(
      AppUpdateErrorCode.downloadFailed,
    );
    await tester.tap(find.text('Update'));
    await tester.pump();
    expect(find.textContaining("Couldn't"), findsOneWidget);
    service.installError = null;
    await tester.tap(find.text('Update'));
    await tester.pump();
    expect(service.installed$, hasLength(1));
  });
}
