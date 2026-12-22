import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/activity_queries.dart';
import 'package:anix/data/services/queries/notification_queries.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// The viewer's AniList notifications: the unread badge, the inbox pages,
/// the activity a notification points to, and notification preferences.
class NotificationRepository {
  NotificationRepository({
    required AniListGraphqlService graphqlService,
    this._accountOptions,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final AccountOptionsRepository? _accountOptions;

  Future<int> getUnreadNotificationCount({bool forceRefresh = false}) async {
    final data = await _graphql.query(
      NotificationQueries.unreadNotificationCountQuery,
      cacheTtl: const Duration(minutes: 3),
      // A background badge: skipped, not queued, when the quota is out.
      maxWait: Duration.zero,
      forceRefresh: forceRefresh,
    );
    return data.object('Viewer').integer('unreadNotificationCount');
  }

  Future<NotificationsPage> getNotifications({
    int page = 1,
    int perPage = 25,
    List<String>? typeIn,
    bool resetNotificationCount = false,
    bool forceRefresh = false,
  }) async {
    final variables = <String, dynamic>{
      'page': page,
      'perPage': perPage,
      if (typeIn != null && typeIn.isNotEmpty) 'typeIn': typeIn,
      if (resetNotificationCount) 'resetNotificationCount': true,
    };

    final data = await _graphql.query(
      NotificationQueries.notificationsQuery,
      variables: variables,
      cacheTtl: const Duration(seconds: 45),
      forceRefresh: forceRefresh || resetNotificationCount,
    );
    if (resetNotificationCount) {
      _graphql.invalidateCache();
    }

    return AniListPage.fromJson(
      _accountOptions.visible(data)['Page'],
      field: 'notifications',
      page: page,
      parse: AppNotification.fromJson,
    );
  }

  Future<FeedActivityItem?> getActivityById(int activityId) async {
    final data = await _graphql.query(
      ActivityQueries.activityByIdQuery,
      variables: {'id': activityId},
      cacheTtl: const Duration(minutes: 1),
    );
    final activity = data.objectOrNull('Activity');
    return activity == null ? null : FeedActivityItem.fromJson(activity);
  }

  Future<NotificationPreferences> getNotificationPreferences({
    bool forceRefresh = false,
  }) async {
    final data = await _graphql.query(
      NotificationQueries.notificationPreferencesQuery,
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
    );
    return NotificationPreferences.fromViewerJson(data.object('Viewer'));
  }

  Future<NotificationPreferences> updateNotificationPreferences({
    required bool airingNotifications,
    required Map<String, bool> options,
  }) async {
    final prefs = NotificationPreferences(
      airingNotifications: airingNotifications,
      options: options,
    );
    final data = await _graphql.query(
      NotificationQueries.updateNotificationPreferencesMutation,
      variables: {
        'airingNotifications': airingNotifications,
        'notificationOptions': prefs.toOptionInputs(),
      },
    );
    _graphql.invalidateCache();
    return NotificationPreferences.fromViewerJson(data.object('UpdateUser'));
  }
}
