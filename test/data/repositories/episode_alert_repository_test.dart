import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_phone_notification_service.dart';
import '../../helpers/sample_entries.dart';

void main() {
  late FakePhoneNotificationService service;
  late UpcomingEpisodesGraphql graphql;
  late EpisodeAlertRepository repo;

  final watching = [
    sampleEntry(id: 1, mediaStatus: 'NOT_YET_RELEASED'),
    sampleEntry(
      id: 2,
      status: MediaListStatus.repeating,
      mediaStatus: 'NOT_YET_RELEASED',
    ),
    // Finished airing, or not being watched: no alerts.
    sampleEntry(id: 3),
    sampleEntry(
      id: 4,
      status: MediaListStatus.planning,
      mediaStatus: 'NOT_YET_RELEASED',
    ),
  ];

  setUp(() {
    service = FakePhoneNotificationService();
    graphql = UpcomingEpisodesGraphql();
    repo = EpisodeAlertRepository(
      graphql: graphql,
      service: service,
      texts: () async => const PlainPhoneNotificationTexts(),
    );
  });

  test('watchedTitles keeps watched titles that still air', () {
    expect(EpisodeAlertRepository.watchedTitles(watching).keys, [501, 502]);
  });

  test('does nothing while phone notifications are off', () async {
    await repo.syncWatching(watching);
    expect(graphql.calls, 0);
    expect(service.scheduled, isEmpty);
  });

  test("follows the account's new-episodes setting", () async {
    service.enabled = true;
    await repo.syncWatching(watching);
    expect(service.scheduled, hasLength(2));

    await repo.setAiringEnabled(false);
    expect(service.scheduled, isEmpty);
    await repo.syncWatching(watching);
    expect(graphql.calls, 1, reason: 'off: no request');

    await repo.setAiringEnabled(true);
    await repo.syncWatching(watching);
    expect(graphql.calls, 2);
    expect(service.scheduled, hasLength(2));
  });

  test('one request schedules every title, then waits for a change', () async {
    service.enabled = true;
    await repo.syncWatching(watching);
    expect(graphql.calls, 1);
    expect(service.scheduled.map((a) => a.id), [501005, 502005]);
    expect(service.scheduled.first.body, 'Episode 5');
    // The list's own title wins over AniList's.
    expect(service.scheduled.first.title, "Frieren: Beyond Journey's End");

    await repo.syncWatching(watching);
    expect(graphql.calls, 1, reason: 'nothing changed: no request');
    expect(service.restores, 0, reason: 'already registered in this run');

    await repo.syncWatching(watching.take(1).toList());
    expect(graphql.calls, 2, reason: 'watched titles changed');
    expect(service.scheduled.map((a) => a.id), [501005]);
  });

  test('a new run of the app registers the saved alerts once', () async {
    service
      ..enabled = true
      ..syncedAt = DateTime.now()
      ..titles = EpisodeAlertRepository.watchedTitles(watching);
    await repo.syncWatching(watching);
    await repo.syncWatching(watching);
    expect(graphql.calls, 0);
    expect(service.restores, 1);
  });

  test('background refresh uses the saved titles twice a day', () async {
    service.enabled = true;
    await repo.syncWatching(watching);
    await repo.syncStored();
    expect(graphql.calls, 1, reason: 'synced moments ago');

    service.syncedAt = DateTime.now().subtract(const Duration(hours: 13));
    await repo.syncStored();
    expect(graphql.calls, 2);
    expect(service.scheduled, hasLength(2));
  });

  test('clear cancels everything', () async {
    service.enabled = true;
    await repo.syncWatching(watching);
    await repo.clear();
    expect(service.scheduled, isEmpty);
    expect(service.titles, isEmpty);
  });
}
