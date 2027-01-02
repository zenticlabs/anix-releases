import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth.dart';
import 'fake_media_repository.dart';
import 'fake_notification_repository.dart';
import 'fake_phone_notification_service.dart';

typedef WelcomeParts = ({
  WelcomeViewModel welcome,
  AuthViewModel auth,
  MyListViewModel list,
  FakeMediaRepository media,
  FakeNotificationRepository inbox,
  FakePhoneNotificationService phone,
});

/// An account that has just signed in, with [titles] on its list, which is
/// still to be loaded.
Future<WelcomeParts> welcomeParts(List<MediaListEntry> titles) async {
  SharedPreferences.setMockInitialValues({
    'anilist_username': 'leo',
    'anilist_user_id': 1,
  });
  final graphql = AniListGraphqlService();
  final auth = AuthViewModel(
    authRepository: AuthRepository(
      graphqlService: graphql,
      storageService: AuthStorageService(
        secureStorage: MemorySecureStorage('fake_token'),
      ),
    ),
    enableDeepLinks: false,
  );
  await auth.initialize();
  final media = FakeMediaRepository()
    ..userListBuilder = (_, type) => [
      for (final entry in titles)
        if (entry.media.type == type) entry,
    ];
  final list = MyListViewModel(mediaRepository: media, authViewModel: auth);
  final inbox = FakeNotificationRepository();
  final notifications = NotificationsViewModel(
    notificationRepository: inbox,
    authViewModel: auth,
  );
  final phone = FakePhoneNotificationService();
  final alerts = UpcomingEpisodesGraphql();
  Future<PlainPhoneNotificationTexts> texts() async =>
      const PlainPhoneNotificationTexts();
  final phoneNotifications = PhoneNotificationsViewModel(
    repository: PhoneNotificationRepository(
      service: phone,
      episodes: EpisodeAlertRepository(
        graphql: alerts,
        service: phone,
        texts: texts,
      ),
      inbox: InboxAlertRepository(
        graphql: alerts,
        service: phone,
        texts: texts,
      ),
    ),
    myListViewModel: list,
    notificationsViewModel: notifications,
  );
  final welcome = WelcomeViewModel(
    authViewModel: auth,
    myListViewModel: list,
    notificationsViewModel: notifications,
    phoneNotificationsViewModel: phoneNotifications,
  );
  addTearDown(() {
    welcome.dispose();
    phoneNotifications.dispose();
    notifications.dispose();
    list.dispose();
    auth.dispose();
    graphql.close();
  });
  return (
    welcome: welcome,
    auth: auth,
    list: list,
    media: media,
    inbox: inbox,
    phone: phone,
  );
}
