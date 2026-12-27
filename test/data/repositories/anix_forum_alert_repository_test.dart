import 'package:anix/data/repositories/anix_forum_alert_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_anix_forum.dart';
import '../../helpers/fake_phone_notification_service.dart';

void main() {
  late ForumWorld world;
  late FakePhoneNotificationService phone;
  late DateTime now;
  late AniXForumAlertRepository alerts;

  setUp(() async {
    world = await ForumWorld.create();
    phone = FakePhoneNotificationService()..enabled = true;
    now = DateTime(2026);
    alerts = AniXForumAlertRepository(
      forum: world.repository,
      service: phone,
      texts: () async => const PlainPhoneNotificationTexts(),
      now: () => now,
    );
  });

  void answer(List<(int, int)> changes) => world.server.answers['GET news'] = {
    'items': [
      for (final (id, at) in changes)
        threadJson(id, more: {'changed_at': at, 'unread': true}),
    ],
  };

  test('tells each change once, asking now and then', () async {
    answer([(1, 100)]);
    await alerts.check();
    expect(phone.shown.map((n) => n.body), ['Thread 1']);
    await alerts.check();
    expect(world.server.calls, hasLength(1));

    now = now.add(AniXForumAlertRepository.every);
    await alerts.check();
    expect(world.server.calls, hasLength(2));
    expect(phone.shown, hasLength(1), reason: 'still unread, already told');

    now = now.add(AniXForumAlertRepository.every);
    answer([(1, 200), (2, 150), (3, 160), (4, 170), (5, 90)]);
    await alerts.check();
    expect(phone.shown.skip(1).map((n) => n.body), [
      'Thread 3',
      'Thread 4',
      'Thread 1',
    ]);
    expect(phone.shown.last.id, phone.shown.first.id);
  });

  test('asks nothing for who never wrote or turned them off', () async {
    world.storage.key = null;
    await alerts.check();
    phone.enabled = false;
    now = now.add(AniXForumAlertRepository.every);
    await alerts.check();
    expect(world.server.calls, isEmpty);
  });

  test('a failure tells nothing and is tried at the next check', () async {
    world.server.answers['GET news'] = 'server';
    await expectLater(alerts.check(), throwsException);
    answer([(1, 100)]);
    await alerts.check();
    expect(phone.shown, hasLength(1));
  });
}
