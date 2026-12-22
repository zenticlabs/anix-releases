import 'package:anix/data/repositories/phone_notification_texts.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/phone_notification_service.dart';
import 'package:anix/data/services/queries/notification_queries.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/domain/utils/adult_titles.dart';

/// Brings the AniList inbox to the phone: the background check reads the
/// newest notifications (one request) and posts the ones not seen yet.
/// AniList only creates the types the account enabled, so its settings
/// decide what arrives. Episodes are left out: [EpisodeAlertRepository]
/// announces them on time.
class InboxAlertRepository {
  InboxAlertRepository({
    required this._graphql,
    required this._service,
    required this._texts,
    this._showsAdult,
  });

  final AniListGraphqlService _graphql;
  final PhoneNotificationService _service;
  final Future<PhoneNotificationTexts> Function() _texts;

  /// Whether the account shows adult titles; null leaves them out.
  final Future<bool> Function()? _showsAdult;

  /// Newest notifications read per check.
  static const int perCheck = 15;

  /// Most notifications posted per check; older ones stay in the app.
  static const int maxPosted = 5;

  /// Posts the notifications newer than the last one seen. The first check
  /// only records where the inbox is, so old items never flood the phone.
  Future<void> check() async {
    if (!await _service.isEnabled() || !_graphql.hasSessionToken) return;
    final data = await _graphql.query(
      NotificationQueries.notificationsQuery,
      variables: const {'page': 1, 'perPage': perCheck},
      forceRefresh: true,
    );
    final showsAdult = await _showsAdult?.call() ?? false;
    final page = (showsAdult ? data : withoutAdultTitles(data))['Page'];
    final raw = page is Map<String, dynamic> ? page['notifications'] : null;
    if (raw is! List<dynamic>) return;
    final items = raw
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .whereType<AppNotification>()
        .toList();
    if (items.isEmpty) return;

    final newest = items.map((n) => n.id).reduce((a, b) => a > b ? a : b);
    final lastId = await _service.getLastInboxId();
    await _service.saveLastInboxId(
      lastId == null || newest > lastId ? newest : lastId,
    );
    if (lastId == null) return;

    final fresh =
        items.where((n) => n.id > lastId && n.type != 'AIRING').toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    if (fresh.isEmpty) return;
    final texts = await _texts();
    for (final n in fresh.skip(
      fresh.length - maxPosted.clamp(0, fresh.length),
    )) {
      await _service.show(
        id: n.id & 0x7fffffff,
        title: texts.inboxTitle(n),
        body: texts.inboxBody(n),
        channelName: texts.activityChannelName(),
        channelDescription: texts.activityChannelDescription(),
      );
    }
  }

  /// Notes that the app already showed the inbox up to [id], so the next
  /// check doesn't post those items.
  Future<void> markSeen(int id) async {
    final lastId = await _service.getLastInboxId();
    if (lastId == null || id > lastId) await _service.saveLastInboxId(id);
  }

  /// Forgets the position (signing out).
  Future<void> clear() => _service.saveLastInboxId(null);
}
