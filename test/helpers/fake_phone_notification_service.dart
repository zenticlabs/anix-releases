import 'package:anix/data/repositories/phone_notification_texts.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/phone_notification_service.dart';
import 'package:anix/data/services/queries/notification_queries.dart';
import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/models/episode_alert.dart';
import 'package:anix/domain/models/notification_models.dart';

/// In-memory alerts service: no plugin, no WorkManager.
class FakePhoneNotificationService extends PhoneNotificationService {
  bool enabled = false;
  bool grantPermission = true;
  bool backgroundRunning = false;
  Map<int, String> titles = {};
  DateTime? syncedAt;
  List<ScheduledEpisodeAlert> scheduled = [];

  bool airing = true;
  bool batteryUnrestricted = true;
  int batteryRequests = 0;
  bool permissionAsked = false;
  int permissionRequests = 0;
  bool turnedDown = false;
  int? lastInboxId;
  ForumAlertPosition? forumPosition;
  final shown = <({int id, String title, String body})>[];

  @override
  Future<bool> isAiringEnabled() async => airing;
  @override
  Future<void> setAiringEnabled(bool value) async => airing = value;
  @override
  Future<bool> wasPermissionAsked() async => permissionAsked;
  @override
  Future<void> markPermissionAsked() async => permissionAsked = true;
  @override
  Future<bool> wereTurnedDown() async => turnedDown;
  @override
  Future<void> saveTurnedDown(bool value) async => turnedDown = value;
  @override
  Future<int?> getLastInboxId() async => lastInboxId;
  @override
  Future<void> saveLastInboxId(int? id) async => lastInboxId = id;
  @override
  Future<ForumAlertPosition> getForumPosition() async =>
      forumPosition ?? (checkedAt: 0, changedAt: 0, announcement: null);
  @override
  Future<void> saveForumPosition(ForumAlertPosition? position) async =>
      forumPosition = position;
  bool announcements = true;
  @override
  Future<bool> areAnnouncementsEnabled() async => announcements;
  @override
  Future<void> setAnnouncementsEnabled(bool value) async =>
      announcements = value;
  @override
  Future<bool> areNotificationsAllowed() async => grantPermission;
  @override
  Future<void> openSystemSettings() async {}
  @override
  Future<bool> isBatteryUnrestricted() async => batteryUnrestricted;
  @override
  Future<void> requestBatteryUnrestricted() async => batteryRequests++;
  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    String channelId = 'anilist_activity',
  }) async => shown.add((id: id, title: title, body: body));
  @override
  Future<bool> isEnabled() async => enabled;
  @override
  Future<void> setEnabled(bool value) async => enabled = value;
  @override
  Future<Map<int, String>> getWatchedTitles() async => titles;
  @override
  Future<void> saveWatchedTitles(Map<int, String> value) async =>
      titles = Map.of(value);
  @override
  Future<DateTime?> getSyncedAt() async => syncedAt;
  @override
  Future<void> saveSyncedAt(DateTime? at) async => syncedAt = at;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grantPermission;
  }

  @override
  Future<void> replaceScheduled(
    List<ScheduledEpisodeAlert> alerts, {
    required String channelName,
    required String channelDescription,
  }) async => scheduled = alerts;
  int restores = 0;
  @override
  Future<void> restoreScheduled() async => restores++;
  @override
  Future<void> cancelScheduled() async => scheduled = [];
  @override
  Future<void> startBackgroundRefresh() async => backgroundRunning = true;
  @override
  Future<void> stopBackgroundRefresh() async => backgroundRunning = false;
}

/// Answers the upcoming-episodes query with one episode per asked title,
/// airing in a day, the inbox query with [inbox], and counts the requests.
class UpcomingEpisodesGraphql extends AniListGraphqlService {
  int calls = 0;
  int inboxCalls = 0;

  /// What happens while a request is on its way; it may fail it.
  Future<void> Function()? meanwhile;

  /// Raw AniList notifications the inbox query returns, newest first.
  List<Map<String, dynamic>> inbox = [];

  @override
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
    String? accessToken,
    Duration? cacheTtl,
    bool forceRefresh = false,
    bool optional = false,
    bool publicData = false,
    Duration maxWait = AniListGraphqlService.maxRateLimitWait,
  }) async {
    calls++;
    await meanwhile?.call();
    if (document == NotificationQueries.notificationsQuery) {
      inboxCalls++;
      return {
        'Page': {'notifications': inbox},
      };
    }
    final ids = (variables['ids'] as List<dynamic>? ?? const []).cast<int>();
    final airingAt =
        DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch ~/
        1000;
    return {
      'Page': {
        'airingSchedules': [
          for (final id in ids)
            {
              'episode': 5,
              'airingAt': airingAt,
              'media': {
                'id': id,
                'title': {'userPreferred': 'Remote $id'},
              },
            },
        ],
      },
    };
  }
}

class PlainPhoneNotificationTexts implements PhoneNotificationTexts {
  const PlainPhoneNotificationTexts();
  @override
  String episodesChannelName() => 'New episodes';
  @override
  String episodesChannelDescription() => 'desc';
  @override
  String activityChannelName() => 'Activity';
  @override
  String activityChannelDescription() => 'desc';
  @override
  String episodeTitle(EpisodeAlert alert) => alert.title;
  @override
  String episodeBody(EpisodeAlert alert) => 'Episode ${alert.episode}';
  @override
  String inboxTitle(AppNotification n) => '${n.type} ${n.highlightText}';
  @override
  String inboxBody(AppNotification n) => '';
  @override
  String forumChannelName() => 'AniX forum';
  @override
  String forumChannelDescription() => 'desc';
  @override
  String forumTitle(AniXThread thread) => 'News';
  @override
  String forumBody(AniXThread thread) => thread.title;
  @override
  String announcementsChannelName() => 'AniX announcements';
  @override
  String announcementsChannelDescription() => 'desc';
  @override
  String announcementTitle(AniXAnnouncement announcement) =>
      announcement.textIn('en').title;
  @override
  String announcementBody(AniXAnnouncement announcement) =>
      announcement.textIn('en').text;
}
