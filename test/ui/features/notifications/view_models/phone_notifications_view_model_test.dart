import 'package:anix/data/repositories/anix_forum_alert_repository.dart';
import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_anix_forum.dart';
import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_notification_repository.dart';
import '../../../../helpers/fake_phone_notification_service.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakePhoneNotificationService service;
  late UpcomingEpisodesGraphql graphql;
  late MyListViewModel myList;
  late NotificationsViewModel inbox;
  late FakeNotificationRepository inboxRepo;
  late PhoneNotificationRepository repository;
  late PhoneNotificationsViewModel vm;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final mediaRepo = FakeMediaRepository()
      ..userListBuilder = (_, type) => type == MediaType.anime
          ? [sampleEntry(id: 1, mediaStatus: 'NOT_YET_RELEASED')]
          : const [];
    myList = MyListViewModel(mediaRepository: mediaRepo, authViewModel: authVm);
    inboxRepo = FakeNotificationRepository();
    inbox = NotificationsViewModel(
      notificationRepository: inboxRepo,
      authViewModel: authVm,
    );
    service = FakePhoneNotificationService();
    graphql = UpcomingEpisodesGraphql();
    Future<PlainPhoneNotificationTexts> texts() async =>
        const PlainPhoneNotificationTexts();
    repository = PhoneNotificationRepository(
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
    vm = PhoneNotificationsViewModel(
      repository: repository,
      myListViewModel: myList,
      notificationsViewModel: inbox,
    );
  });

  tearDown(() {
    vm.dispose();
    inbox.dispose();
    myList.dispose();
  });

  test('starting turns everything on and asks the permission once', () async {
    await vm.start();
    expect(service.enabled, isTrue);
    expect(service.backgroundRunning, isTrue);
    expect(service.permissionRequests, 1);

    await myList.loadLists(both: true);
    await pumpEventQueue();
    expect(service.scheduled, hasLength(1));

    await vm.signedOut();
    final again = PhoneNotificationsViewModel(
      repository: PhoneNotificationRepository(
        service: service,
        episodes: EpisodeAlertRepository(
          graphql: graphql,
          service: service,
          texts: () async => const PlainPhoneNotificationTexts(),
        ),
        inbox: InboxAlertRepository(
          graphql: graphql,
          service: service,
          texts: () async => const PlainPhoneNotificationTexts(),
        ),
      ),
      myListViewModel: myList,
      notificationsViewModel: inbox,
    );
    addTearDown(again.dispose);
    await again.start();
    expect(service.permissionRequests, 1, reason: 'asked only once');
  });

  test('a blocked permission shows up and can be asked again', () async {
    service.grantPermission = false;
    await vm.start();
    expect(vm.allowed, isFalse);
    service.grantPermission = true;
    await vm.requestPermission();
    expect(vm.allowed, isTrue);
  });

  test('allowed again, it tells what comes from then on', () async {
    void receive(int id) => graphql.inbox.insert(0, {
      'id': id,
      'type': 'FOLLOWING',
      'createdAt': 1700000000,
      'user': {'id': id, 'name': 'user$id'},
    });
    graphql.sessionToken = 'tok';
    service.grantPermission = false;
    await vm.start();
    receive(11);
    service.grantPermission = true;
    await vm.requestPermission();
    await pumpEventQueue();
    receive(12);
    await repository.runBackgroundCheck();
    expect(service.shown.map((n) => n.id), [12]);
  });

  test('the AniList new-episodes switch drives the episode alerts', () async {
    await vm.start();
    await myList.loadLists(both: true);
    await pumpEventQueue();
    expect(service.scheduled, hasLength(1));

    await inbox.loadPreferences();
    await inbox.toggleAiringNotifications(false);
    await pumpEventQueue();
    expect(service.airing, isFalse);
    expect(service.scheduled, isEmpty);

    await inbox.toggleAiringNotifications(true);
    await pumpEventQueue();
    expect(service.scheduled, hasLength(1));
  });

  test('inbox items shown in the app are marked as seen', () async {
    await vm.start();
    await inbox.loadNotifications();
    await pumpEventQueue();
    expect(service.lastInboxId, 103);
  });

  test('signing out stops everything', () async {
    await vm.start();
    await myList.loadLists(both: true);
    await pumpEventQueue();
    await vm.signedOut();
    expect(service.enabled, isFalse);
    expect(service.backgroundRunning, isFalse);
    expect(service.scheduled, isEmpty);
    expect(service.lastInboxId, isNull);
  });

  test('leaving battery optimization is offered, never asked for', () async {
    service.batteryUnrestricted = false;
    await vm.start();
    expect(service.batteryRequests, 0);
    expect(vm.backgroundUnrestricted, isFalse);

    await vm.allowBackground();
    expect(service.batteryRequests, 1);

    service.batteryUnrestricted = true;
    await vm.refreshAllowed();
    expect(vm.backgroundUnrestricted, isTrue);
  });

  test(
    "AniX's announcements have a switch only where there is a forum",
    () async {
      await vm.loadAnnouncements();
      expect(vm.announcements, isNull);

      final world = await ForumWorld.create();
      final withForum = PhoneNotificationsViewModel(
        repository: PhoneNotificationRepository(
          service: service,
          episodes: repository.episodes,
          inbox: repository.inbox,
          forum: AniXForumAlertRepository(
            forum: world.repository,
            service: service,
            texts: () async => const PlainPhoneNotificationTexts(),
          ),
        ),
        myListViewModel: myList,
        notificationsViewModel: inbox,
      );
      addTearDown(withForum.dispose);
      await withForum.loadAnnouncements();
      expect(withForum.announcements, isTrue);
      await withForum.setAnnouncements(false);
      expect(withForum.announcements, isFalse);
      expect(await service.areAnnouncementsEnabled(), isFalse);
    },
  );
}
