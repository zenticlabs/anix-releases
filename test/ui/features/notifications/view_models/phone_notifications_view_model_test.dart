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
    vm = PhoneNotificationsViewModel(
      repository: PhoneNotificationRepository(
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
      ),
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

  test(
    'asks once to leave battery optimization after the permission',
    () async {
      service.batteryUnrestricted = false;
      await vm.start();
      expect(service.batteryRequests, 1);
      expect(vm.backgroundUnrestricted, isFalse);

      service.batteryUnrestricted = true;
      await vm.refreshAllowed();
      expect(vm.backgroundUnrestricted, isTrue);
    },
  );

  test('no battery prompt when notifications were denied', () async {
    service
      ..grantPermission = false
      ..batteryUnrestricted = false;
    await vm.start();
    expect(service.batteryRequests, 0);
  });
}
