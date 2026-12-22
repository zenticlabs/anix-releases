import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_phone_notification_service.dart';

Map<String, dynamic> _follow(int id) => {
  'id': id,
  'type': 'FOLLOWING',
  'createdAt': 1700000000,
  'user': {'id': id, 'name': 'user$id'},
};

void main() {
  late FakePhoneNotificationService service;
  late UpcomingEpisodesGraphql graphql;
  late InboxAlertRepository repo;

  setUp(() {
    service = FakePhoneNotificationService()..enabled = true;
    graphql = UpcomingEpisodesGraphql()..sessionToken = 'tok';
    repo = InboxAlertRepository(
      graphql: graphql,
      service: service,
      texts: () async => const PlainPhoneNotificationTexts(),
    );
  });

  test('the first check only records where the inbox is', () async {
    graphql.inbox = [_follow(12), _follow(11)];
    await repo.check();
    expect(service.shown, isEmpty);
    expect(service.lastInboxId, 12);
  });

  test('adult titles are announced only to accounts that show them', () async {
    graphql.inbox = [
      {
        'id': 12,
        'type': 'RELATED_MEDIA_ADDITION',
        'createdAt': 1700000000,
        'media': {
          'id': 1,
          'isAdult': true,
          'title': {'userPreferred': 'A'},
        },
      },
    ];
    for (final showsAdult in [false, true]) {
      service.lastInboxId = 11;
      await InboxAlertRepository(
        graphql: graphql,
        service: service,
        texts: () async => const PlainPhoneNotificationTexts(),
        showsAdult: () async => showsAdult,
      ).check();
      expect(service.shown, hasLength(showsAdult ? 1 : 0));
    }
  });

  test('posts only new items, oldest first, never airing ones', () async {
    service.lastInboxId = 11;
    graphql.inbox = [
      _follow(14),
      {
        'id': 13,
        'type': 'AIRING',
        'createdAt': 1700000000,
        'episode': 3,
        'media': {
          'id': 1,
          'title': {'userPreferred': 'Frieren'},
        },
      },
      _follow(12),
      _follow(11),
    ];
    await repo.check();
    expect(service.shown.map((s) => s.id), [12, 14]);
    expect(service.shown.first.title, 'FOLLOWING user12');
    expect(service.lastInboxId, 14);

    await repo.check();
    expect(service.shown, hasLength(2), reason: 'nothing new');
  });

  test('caps a burst at maxPosted', () async {
    service.lastInboxId = 0;
    graphql.inbox = [for (var id = 20; id > 10; id--) _follow(id)];
    await repo.check();
    expect(service.shown, hasLength(InboxAlertRepository.maxPosted));
    expect(service.shown.last.id, 20);
  });

  test('items seen in the app are not posted', () async {
    service.lastInboxId = 10;
    await repo.markSeen(12);
    graphql.inbox = [_follow(12), _follow(11)];
    await repo.check();
    expect(service.shown, isEmpty);
  });

  test('off, signed out or without a token: no request', () async {
    graphql.sessionToken = null;
    await repo.check();
    service.enabled = false;
    graphql.sessionToken = 'tok';
    await repo.check();
    expect(graphql.inboxCalls, 0);
  });
}
