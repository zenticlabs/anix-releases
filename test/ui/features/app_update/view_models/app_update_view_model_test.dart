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

  test('checks at most once per interval', () async {
    await vm.check();
    await vm.check();
    expect(service.fetches, 1);
    now = now.add(AppUpdateViewModel.checkInterval);
    await vm.check();
    expect(service.fetches, 2);
  });

  test('offline at launch, looks again soon, but not at each return', () async {
    final published = service.latest;
    service.latest = null;
    await vm.check();
    expect(vm.available, isNull);

    service.latest = published;
    await vm.check();
    expect(service.fetches, 1, reason: 'a moment later');
    now = now.add(AppUpdateViewModel.retryInterval);
    await vm.check();
    expect(vm.available?.versionCode, 2);
  });

  test('a later check that fails keeps the version found', () async {
    await vm.check();
    service.latest = null;
    now = now.add(AppUpdateViewModel.checkInterval);
    await vm.check();
    expect(service.fetches, 2);
    expect(vm.available?.versionCode, 2);
  });

  test('a postponed version stays in Settings without a prompt', () async {
    await vm.check();
    await vm.postpone();
    now = now.add(AppUpdateViewModel.checkInterval);
    await vm.check();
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

  group('the Google Play build', () {
    late AppUpdateViewModel store;
    setUp(
      () => store = AppUpdateViewModel(
        repository: AppUpdateRepository(service: service, now: () => now),
        updatesItself: false,
        now: () => now,
      ),
    );
    tearDown(() => store.dispose());

    Future<void> comeBackAfter(Duration time) {
      now = now.add(time);
      return store.check();
    }

    test('reads its version and never looks outside the store', () async {
      await store.check();
      expect(store.installed?.versionName, '1.0.0');
      expect((store.available, store.promptPending), (null, false));
      await store.openStoreUpdate();
      expect((service.fetches, service.storeOpened), (0, 0));
    });

    test("offers the store's version again a day after a refusal", () async {
      service
        ..store = 30
        ..acceptsStore = false;
      await store.check();
      expect(store.promptPending, isTrue);
      store.markPrompted();
      await store.openStoreUpdate();
      expect(service.storeOpened, 1);

      await comeBackAfter(AppUpdateViewModel.checkInterval);
      expect(store.promptPending, isFalse);
      await comeBackAfter(AppUpdateRepository.remindAfter);
      expect(store.promptPending, isTrue);
    });

    test('a newer one is offered whatever was refused before', () async {
      service
        ..store = 30
        ..acceptsStore = false;
      await store.check();
      await store.openStoreUpdate();
      service.store = 31;
      await comeBackAfter(AppUpdateViewModel.checkInterval);
      expect(store.promptPending, isTrue);
    });

    test('one that is accepted is not put off', () async {
      service.store = 30;
      await store.check();
      await store.openStoreUpdate();
      expect(service.postponedValue, isNull);
    });
  });
}
