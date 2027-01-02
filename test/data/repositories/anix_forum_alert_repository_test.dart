import 'package:anix/data/repositories/anix_forum_alert_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_anix_forum.dart';
import '../../helpers/fake_phone_notification_service.dart';

void main() {
  late ForumWorld world;
  late FakePhoneNotificationService phone;
  late DateTime now;
  late AniXForumAlertRepository alerts;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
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

  void answer(
    List<(int, int)> changes, {
    List<int> announcements = const [],
    int? after = 0,
  }) =>
      world
          .server
          .answers['GET news${after == null ? '' : '?after=$after'}'] = {
        'items': [
          for (final (id, at) in changes)
            threadJson(id, more: {'changed_at': at, 'unread': true}),
        ],
        'announcements': [for (final id in announcements) announcementJson(id)],
      };

  test('tells each change once, asking now and then', () async {
    answer([(1, 100)], after: null);
    await alerts.check();
    expect(phone.shown.map((n) => n.body), ['Thread 1']);
    await alerts.check();
    expect(world.server.calls, hasLength(1));

    now = now.add(AniXForumAlertRepository.every);
    answer([(1, 100)]);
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

  test('asks nothing for who turned them off', () async {
    phone.enabled = false;
    await alerts.check();
    expect(world.server.calls, isEmpty);
  });

  test('tells announcements once, and none from before it listened', () async {
    // Who never wrote hears of them too, without a key.
    world.storage.key = null;
    answer([], announcements: [7], after: null);
    await alerts.check();
    expect(phone.shown, isEmpty);
    expect(world.server.calls.single.key, isNull);

    now = now.add(AniXForumAlertRepository.every);
    answer([], announcements: [9, 8], after: 7);
    await alerts.check();
    expect(phone.shown.map((n) => n.title), ['News 8', 'News 9']);

    // Read in the app first.
    await world.repository.markAnnouncementSeen(10);
    now = now.add(AniXForumAlertRepository.every);
    answer([], after: 10);
    await alerts.check();
    expect(world.server.asked.last, 'GET news?after=10');
    expect(phone.shown, hasLength(2));
  });

  test('turned off, announcements pass without coming back later', () async {
    phone.announcements = false;
    answer([], after: null);
    await alerts.check();
    now = now.add(AniXForumAlertRepository.every);
    answer([(1, 100)], announcements: [1]);
    await alerts.check();
    expect(phone.shown.map((n) => n.body), ['Thread 1']);

    phone.announcements = true;
    now = now.add(AniXForumAlertRepository.every);
    answer([(1, 100)], after: 1);
    await alerts.check();
    expect(phone.shown, hasLength(1));
  });

  test('a failure tells nothing and is tried at the next check', () async {
    world.server.answers['GET news'] = 'server';
    await expectLater(alerts.check(), throwsException);
    answer([(1, 100)], after: null);
    await alerts.check();
    expect(phone.shown, hasLength(1));
  });
}
