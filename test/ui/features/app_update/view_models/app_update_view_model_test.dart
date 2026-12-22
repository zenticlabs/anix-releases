import 'package:anix/data/repositories/app_update_repository.dart';
import 'package:anix/domain/models/app_update.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_app_update_service.dart';

void main() {
  late FakeAppUpdateService service;
  late DateTime now;
  late AppUpdateViewModel vm;

  setUp(() {
    service = FakeAppUpdateService()..latest = sampleUpdate();
    now = DateTime(2026, 12, 14, 10);
    vm = AppUpdateViewModel(
      repository: AppUpdateRepository(service: service, now: () => now),
      now: () => now,
    );
  });

  tearDown(() => vm.dispose());

  test('finds a newer version and asks to show it once', () async {
    await vm.check();
    expect(vm.installed?.versionName, '1.0.0');
    expect(vm.available?.versionCode, 2);
    expect(vm.promptPending, isTrue);
    vm.markPrompted();
    expect(vm.promptPending, isFalse);
  });

  test('checks at most once per interval unless forced', () async {
    await vm.check();
    await vm.check();
    expect(service.fetches, 1);
    await vm.check(force: true);
    expect(service.fetches, 2);
    now = now.add(AppUpdateViewModel.checkInterval);
    await vm.check();
    expect(service.fetches, 3);
  });

  test('a postponed version stays in Settings without a prompt', () async {
    await vm.check();
    await vm.postpone();
    await vm.check(force: true);
    expect(vm.available, isNotNull);
    expect(vm.promptPending, isFalse);
  });

  test('installs with progress and keeps the error', () async {
    await vm.check();
    final progress = <double?>[];
    vm.addListener(() => progress.add(vm.progress));
    await vm.install();
    expect(service.installed$, hasLength(1));
    expect(progress, containsAllInOrder([0.0, 0.5, 1.0, null]));

    service.installError = const AppUpdateException(
      AppUpdateErrorCode.corruptDownload,
    );
    await vm.install();
    expect(vm.error, isA<AppUpdateException>());
    expect(vm.progress, isNull);
  });

  test('nothing to offer when the installed version is unknown', () async {
    service.installed = null;
    await vm.check();
    expect(vm.available, isNull);
    expect(service.fetches, 0);
  });

  test('a store build reads its version but never looks for one', () async {
    final store = AppUpdateViewModel(
      repository: AppUpdateRepository(service: service, now: () => now),
      updatesItself: false,
      now: () => now,
    );
    await store.check(force: true);
    expect(store.installed?.versionName, '1.0.0');
    expect(store.available, isNull);
    expect(service.fetches, 0);
    store.dispose();
  });
}
