import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_phone_notification_service.dart';

void main() {
  group('offered by the app', () {
    late FakePhoneNotificationService service;
    late PhoneNotificationRepository repo;

    setUp(() {
      service = FakePhoneNotificationService();
      final graphql = UpcomingEpisodesGraphql();
      Future<PlainPhoneNotificationTexts> texts() async =>
          const PlainPhoneNotificationTexts();
      repo = PhoneNotificationRepository(
        service: service,
        episodes: EpisodeAlertRepository(
          graphql: graphql,
          service: service,
          texts: texts,
        ),
        inbox: InboxAlertRepository(
          graphql: graphql,
          service: service,
          texts: texts,
        ),
      );
    });

    test('a yes asks Android, once', () async {
      await repo.answer(PhoneNotificationsAnswer.yes);
      await repo.activate();
      expect(service.permissionRequests, 1);
      expect(service.enabled, isTrue);
      expect(service.backgroundRunning, isTrue);
    });

    test('a no holds where Android allows them without asking, until the '
        'user allows them in the settings', () async {
      await repo.answer(PhoneNotificationsAnswer.no);
      await repo.activate();
      expect(service.permissionRequests, 0);
      expect(service.enabled, isFalse);
      expect(service.backgroundRunning, isFalse);
      expect(await repo.notificationsAllowed(), isFalse);

      await repo.requestPermission();
      expect(service.enabled, isTrue);
      expect(service.backgroundRunning, isTrue);
      expect(await repo.notificationsAllowed(), isTrue);
    });

    test('without an answer Android is not asked either', () async {
      await repo.answer(PhoneNotificationsAnswer.notAsked);
      await repo.activate();
      expect(service.permissionRequests, 0);
      expect(service.enabled, isTrue);
    });
  });

  test('blocked in Android it asks for nothing, and tells only what comes '
      'after', () async {
    final service = FakePhoneNotificationService()
      ..enabled = true
      ..titles = {1: 'Frieren'}
      ..lastInboxId = 10;
    final graphql = UpcomingEpisodesGraphql()..sessionToken = 'tok';
    Future<PlainPhoneNotificationTexts> texts() async =>
        const PlainPhoneNotificationTexts();
    final repo = PhoneNotificationRepository(
      service: service,
      episodes: EpisodeAlertRepository(
        graphql: graphql,
        service: service,
        texts: texts,
      ),
      inbox: InboxAlertRepository(
        graphql: graphql,
        service: service,
        texts: texts,
      ),
    );
    void receive(int id) => graphql.inbox.insert(0, {
      'id': id,
      'type': 'FOLLOWING',
      'createdAt': 1700000000,
      'user': {'id': id, 'name': 'user$id'},
    });

    service.grantPermission = false;
    receive(11);
    await repo.runBackgroundCheck();
    expect(graphql.calls, 0);

    service.grantPermission = true;
    await repo.runBackgroundCheck();
    expect(service.scheduled, hasLength(1));
    expect(service.shown, isEmpty);

    receive(12);
    await repo.runBackgroundCheck();
    expect(service.shown.map((n) => n.id), [12]);
  });
}
