import 'package:anix/data/repositories/app_update_repository.dart';
import 'package:anix/domain/models/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_app_update_service.dart';

void main() {
  late FakeAppUpdateService service;
  late DateTime now;
  late AppUpdateRepository repository;
  const installed = InstalledVersion(versionCode: 2, versionName: '1.0.1');

  setUp(() {
    service = FakeAppUpdateService();
    now = DateTime(2026, 12, 14, 10);
    repository = AppUpdateRepository(service: service, now: () => now);
  });

  test('offers only versions newer than the installed one', () async {
    service.latest = sampleUpdate();
    expect(await repository.newerThan(installed), isNull);
    service.latest = sampleUpdate(versionCode: 3);
    expect((await repository.newerThan(installed))?.versionCode, 3);
  });

  test('a postponed version comes back after a day', () async {
    final update = sampleUpdate(versionCode: 3);
    expect(await repository.shouldPrompt(update), isTrue);
    await repository.postpone(update);
    expect(await repository.shouldPrompt(update), isFalse);
    expect(await repository.shouldPrompt(sampleUpdate(versionCode: 4)), isTrue);
    now = now.add(AppUpdateRepository.remindAfter);
    expect(await repository.shouldPrompt(update), isTrue);
  });
}
