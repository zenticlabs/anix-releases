import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/anix_forum_alert_repository.dart';
import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/anix_forum_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/phone_notification_service.dart';
import 'package:anix/ui/core/l10n/phone_notification_texts.dart';
import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

/// Builds the phone notifications repository: shared by the app's
/// composition root and the background check below.
PhoneNotificationRepository createPhoneNotificationRepository({
  required AniListGraphqlService graphqlService,
  required AuthStorageService storage,
  required AniXForumRepository forumRepository,
}) {
  final service = PhoneNotificationService();
  Future<L10nPhoneNotificationTexts> texts() async =>
      L10nPhoneNotificationTexts.forLanguage(await storage.getLanguageCode());
  return PhoneNotificationRepository(
    service: service,
    episodes: EpisodeAlertRepository(
      graphql: graphqlService,
      service: service,
      texts: texts,
    ),
    inbox: InboxAlertRepository(
      graphql: graphqlService,
      service: service,
      texts: texts,
      showsAdult: () async =>
          !AppConfig.isPlayStore && await storage.getShowAdultContent(),
    ),
    forum: AniXForumAlertRepository(
      forum: forumRepository,
      service: service,
      texts: texts,
    ),
  );
}

/// Registers [phoneNotificationsCallbackDispatcher] with WorkManager; call
/// once at startup, before any task is scheduled.
Future<void> initializePhoneNotificationsBackground() async {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await Workmanager().initialize(phoneNotificationsCallbackDispatcher);
  } catch (e) {
    debugPrint('Phone notifications background init failed: $e');
  }
}

/// Runs in a background isolate every
/// [PhoneNotificationService.backgroundInterval]: posts new AniList inbox
/// items and refreshes the episode schedule, signed in with the saved token.
@pragma('vm:entry-point')
void phoneNotificationsCallbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    if (task != PhoneNotificationService.backgroundTask) return true;
    try {
      final storage = AuthStorageService();
      final graphql = AniListGraphqlService()
        ..sessionToken = await storage.getToken();
      await createPhoneNotificationRepository(
        graphqlService: graphql,
        storage: storage,
        forumRepository: AniXForumRepository(
          service: AniXForumService(),
          storage: storage,
        ),
      ).runBackgroundCheck();
      return true;
    } catch (e) {
      debugPrint('Phone notifications background check failed: $e');
      // Retried by WorkManager with backoff.
      return false;
    }
  });
}
