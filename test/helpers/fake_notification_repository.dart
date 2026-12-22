import 'package:anix/data/repositories/notification_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/notification_models.dart';

/// Notifications from memory: a few sample items, preferences and an unread
/// count, recording the type filters asked for.
class FakeNotificationRepository extends NotificationRepository {
  FakeNotificationRepository({this.unread = 2})
    : super(graphqlService: AniListGraphqlService());

  int unread;
  bool throwOnUpdatePreferences = false;
  final List<List<String>?> requestedTypeFilters = [];
  NotificationPreferences prefs = const NotificationPreferences(
    airingNotifications: true,
    options: {
      'ACTIVITY_REPLY': true,
      'ACTIVITY_REPLY_SUBSCRIBED': true,
      'ACTIVITY_LIKE': true,
      'ACTIVITY_REPLY_LIKE': true,
      'ACTIVITY_MENTION': true,
      'FOLLOWING': true,
      'RELATED_MEDIA_ADDITION': true,
      'MEDIA_DATA_CHANGE': false,
      'MEDIA_MERGE': true,
      'MEDIA_DELETION': true,
    },
  );

  final List<AppNotification> allItems = [
    AppNotification.fromJson({
      'id': 101,
      'type': 'AIRING',
      'episode': 12,
      'contexts': ['Episode ', ' of ', ' aired.'],
      'createdAt': 1700001000,
      'media': {
        'id': 918,
        'type': 'ANIME',
        'title': {'userPreferred': 'Gintama'},
      },
    })!,
    AppNotification.fromJson({
      'id': 102,
      'type': 'ACTIVITY_REPLY',
      'activityId': 55,
      'createdAt': 1700000900,
      'user': {'id': 9, 'name': 'alice'},
    })!,
    AppNotification.fromJson({
      'id': 103,
      'type': 'FOLLOWING',
      'createdAt': 1700000700,
      'user': {'id': 10, 'name': 'bob'},
    })!,
  ];

  @override
  Future<int> getUnreadNotificationCount({bool forceRefresh = false}) async =>
      unread;

  @override
  Future<NotificationsPage> getNotifications({
    int page = 1,
    int perPage = 25,
    List<String>? typeIn,
    bool resetNotificationCount = false,
    bool forceRefresh = false,
  }) async {
    requestedTypeFilters.add(typeIn);
    if (resetNotificationCount) {
      unread = 0;
    }
    final filtered = typeIn == null
        ? allItems
        : allItems.where((n) => typeIn.contains(n.type)).toList();
    return NotificationsPage(
      items: filtered,
      hasNextPage: false,
      currentPage: page,
    );
  }

  @override
  Future<NotificationPreferences> getNotificationPreferences({
    bool forceRefresh = false,
  }) async => prefs;

  @override
  Future<NotificationPreferences> updateNotificationPreferences({
    required bool airingNotifications,
    required Map<String, bool> options,
  }) async {
    if (throwOnUpdatePreferences) {
      throw const AniListException(AniListErrorCode.saveEntryFailed);
    }
    prefs = NotificationPreferences(
      airingNotifications: airingNotifications,
      options: Map<String, bool>.from(options),
    );
    return prefs;
  }
}
