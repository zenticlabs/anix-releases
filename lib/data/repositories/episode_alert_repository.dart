import 'package:anix/data/repositories/phone_notification_texts.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/phone_notification_service.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/domain/models/episode_alert.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// New-episode alerts: keeps a local notification scheduled for the next
/// episodes of the anime the user is watching. AniList has no push, but it
/// knows when each episode airs, so one request (all titles at once) covers
/// the coming weeks; it runs at most every [syncInterval] or when the
/// watched titles change, and every [backgroundInterval] in the background.
/// Follows the account's "new episodes" AniList setting.
class EpisodeAlertRepository {
  EpisodeAlertRepository({
    required this._graphql,
    required this._service,
    required this._texts,
  });

  final AniListGraphqlService _graphql;
  final PhoneNotificationService _service;
  final Future<PhoneNotificationTexts> Function() _texts;

  static const Duration syncInterval = Duration(hours: 6);

  /// Most alerts kept scheduled (Android caps alarms per app at 500).
  static const int maxAlerts = 50;

  static const Duration backgroundInterval = Duration(hours: 12);

  /// Whether this run of the app already registered the alerts: Android only
  /// drops them when it stops the app, so once is enough.
  bool _registered = false;

  Future<bool> _isActive() async =>
      await _service.isEnabled() && await _service.isAiringEnabled();

  /// Follows the account's "new episodes" setting: off cancels the alerts,
  /// on schedules them again at the next sync.
  Future<void> setAiringEnabled(bool value) async {
    if (value == await _service.isAiringEnabled()) return;
    await _service.setAiringEnabled(value);
    await _service.saveSyncedAt(null);
    if (!value) await _service.cancelScheduled();
  }

  /// Drops everything (signing out).
  Future<void> clear() async {
    await _service.cancelScheduled();
    await _service.saveWatchedTitles(const {});
    await _service.saveSyncedAt(null);
  }

  /// Schedules alerts for the airing titles in [animeEntries] marked as
  /// watching or rewatching. When nothing changed in the last
  /// [syncInterval] (and not [force]) it skips the request and, the first
  /// time, registers the saved alerts again instead.
  Future<void> syncWatching(
    List<MediaListEntry> animeEntries, {
    bool force = false,
  }) async {
    if (!await _isActive()) return;
    final titles = watchedTitles(animeEntries);
    final stored = await _service.getWatchedTitles();
    final syncedAt = await _service.getSyncedAt();
    final fresh =
        syncedAt != null &&
        DateTime.now().difference(syncedAt) < syncInterval &&
        _sameKeys(titles, stored);
    if (fresh && !force) {
      if (!_registered) await _service.restoreScheduled();
      _registered = true;
      return;
    }
    await _service.saveWatchedTitles(titles);
    // Until they are scheduled, so that a request that fails is tried again.
    await _service.saveSyncedAt(null);
    await _schedule(titles);
  }

  /// The background refresh, at most every [backgroundInterval]: same as
  /// [syncWatching] with the titles saved by the app.
  Future<void> syncStored() async {
    if (!await _isActive()) return;
    final syncedAt = await _service.getSyncedAt();
    if (syncedAt != null &&
        DateTime.now().difference(syncedAt) < backgroundInterval) {
      return;
    }
    await _schedule(await _service.getWatchedTitles());
  }

  /// Media id → title for entries being watched that still air episodes.
  static Map<int, String> watchedTitles(List<MediaListEntry> entries) => {
    for (final entry in entries)
      if ((entry.status == MediaListStatus.current ||
              entry.status == MediaListStatus.repeating) &&
          entry.media.type == MediaType.anime &&
          (entry.media.nextAiringEpisode != null ||
              entry.media.status == 'NOT_YET_RELEASED'))
        entry.mediaId: entry.media.title.userPreferred,
  };

  Future<void> _schedule(Map<int, String> titles) async {
    if (titles.isEmpty) {
      await _service.cancelScheduled();
      await _service.saveSyncedAt(DateTime.now());
      return;
    }
    final alerts = await upcoming(titles);
    final texts = await _texts();
    // Signed out, or turned off, while the request was on its way.
    if (!await _isActive() ||
        !_sameKeys(titles, await _service.getWatchedTitles())) {
      return;
    }
    await _service.replaceScheduled(
      [
        for (final alert in alerts)
          ScheduledEpisodeAlert(
            id: alert.notificationId,
            at: alert.airingAt,
            title: texts.episodeTitle(alert),
            body: texts.episodeBody(alert),
          ),
      ],
      channelName: texts.episodesChannelName(),
      channelDescription: texts.episodesChannelDescription(),
    );
    _registered = true;
    await _service.saveSyncedAt(DateTime.now());
  }

  /// The next episodes (soonest first) of [titles], one request.
  Future<List<EpisodeAlert>> upcoming(Map<int, String> titles) async {
    final data = await _graphql.query(
      MediaQueries.upcomingEpisodesQuery,
      variables: {'ids': titles.keys.toList(), 'perPage': maxAlerts},
      cacheTtl: const Duration(minutes: 30),
    );
    final page = data['Page'];
    final nodes = page is Map<String, dynamic> ? page['airingSchedules'] : null;
    if (nodes is! List<dynamic>) return const [];
    final now = DateTime.now();
    return nodes
        .whereType<Map<String, dynamic>>()
        .map((node) => EpisodeAlert.fromJson(node, titles: titles))
        .whereType<EpisodeAlert>()
        .where((alert) => alert.airingAt.isAfter(now))
        .toList();
  }

  static bool _sameKeys(Map<int, String> a, Map<int, String> b) =>
      a.length == b.length && a.keys.every(b.containsKey);
}
