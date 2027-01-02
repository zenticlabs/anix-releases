import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

/// One notification to show at [at]: texts already in the user's language.
class ScheduledEpisodeAlert {
  const ScheduledEpisodeAlert({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// When AniX's forum was asked for news, and the newest of what it told: the
/// change of a thread, in seconds, and the number of an announcement (null
/// before the first answer).
typedef ForumAlertPosition = ({
  int checkedAt,
  int changedAt,
  int? announcement,
});

/// Raw I/O for the notifications shown on the phone: the local-notification
/// plugin (episodes scheduled at airing time, AniList inbox items shown at
/// once), the periodic background check (WorkManager) and their stored
/// state.
class PhoneNotificationService {
  PhoneNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    Workmanager? workmanager,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _workmanager = workmanager ?? Workmanager();

  final FlutterLocalNotificationsPlugin _plugin;
  final Workmanager _workmanager;

  static const _enabledKey = 'anix_episode_alerts_enabled';
  static const _titlesKey = 'anix_episode_alerts_titles';
  static const _syncedAtKey = 'anix_episode_alerts_synced_at';
  static const _scheduledKey = 'anix_episode_alerts_scheduled';
  static const _airingKey = 'anix_episode_alerts_airing';
  static const _permissionAskedKey = 'anix_phone_notifications_asked';
  static const _turnedDownKey = 'anix_phone_notifications_turned_down';
  static const _lastInboxIdKey = 'anix_phone_notifications_last_inbox_id';
  static const _forumCheckedKey = 'anix_forum_alerts_checked_at';
  static const _forumChangedKey = 'anix_forum_alerts_changed_at';
  static const _forumAnnouncementKey = 'anix_forum_alerts_announcement';
  static const _announcementsKey = 'anix_announcement_alerts';

  /// Unique name of the periodic background check.
  static const backgroundTask = 'anix_episode_alerts_refresh';

  static const _channelId = 'new_episodes';
  static const _inboxChannelId = 'anilist_activity';
  static const forumChannelId = 'anix_forum';
  static const announcementsChannelId = 'anix_announcements';

  bool _initialized = false;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(
          '@drawable/anix_suri_icon_monochrome',
        ),
      ),
    );
    _initialized = true;
  }

  Future<bool> isEnabled() async =>
      (await _prefs).getBool(_enabledKey) ?? false;

  Future<void> setEnabled(bool value) async =>
      (await _prefs).setBool(_enabledKey, value);

  /// Titles being watched (media id → title shown to the user), which the
  /// background refresh uses without signing in.
  Future<Map<int, String>> getWatchedTitles() async {
    final raw = (await _prefs).getString(_titlesKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final e in decoded.entries)
          if (int.tryParse(e.key) case final id? when e.value is String)
            id: e.value as String,
      };
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveWatchedTitles(Map<int, String> titles) async {
    final prefs = await _prefs;
    if (titles.isEmpty) {
      await prefs.remove(_titlesKey);
    } else {
      await prefs.setString(
        _titlesKey,
        jsonEncode({for (final e in titles.entries) '${e.key}': e.value}),
      );
    }
  }

  Future<DateTime?> getSyncedAt() async {
    final ms = (await _prefs).getInt(_syncedAtKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> saveSyncedAt(DateTime? at) async {
    final prefs = await _prefs;
    if (at == null) {
      await prefs.remove(_syncedAtKey);
    } else {
      await prefs.setInt(_syncedAtKey, at.millisecondsSinceEpoch);
    }
  }

  /// Mirror of the account's "new episodes" AniList setting (on by default).
  Future<bool> isAiringEnabled() async =>
      (await _prefs).getBool(_airingKey) ?? true;

  Future<void> setAiringEnabled(bool value) async =>
      (await _prefs).setBool(_airingKey, value);

  /// Whether the app already asked for the notification permission once.
  Future<bool> wasPermissionAsked() async =>
      (await _prefs).getBool(_permissionAskedKey) ?? false;

  Future<void> markPermissionAsked() async =>
      (await _prefs).setBool(_permissionAskedKey, true);

  /// Whether the user said no to them in the app, which Android may allow all
  /// the same (up to Android 12 it does without asking).
  Future<bool> wereTurnedDown() async =>
      (await _prefs).getBool(_turnedDownKey) ?? false;

  Future<void> saveTurnedDown(bool value) async =>
      (await _prefs).setBool(_turnedDownKey, value);

  /// Id of the newest AniList notification already shown or seen.
  Future<int?> getLastInboxId() async => (await _prefs).getInt(_lastInboxIdKey);

  Future<void> saveLastInboxId(int? id) async {
    final prefs = await _prefs;
    if (id == null) {
      await prefs.remove(_lastInboxIdKey);
    } else {
      await prefs.setInt(_lastInboxIdKey, id);
    }
  }

  Future<ForumAlertPosition> getForumPosition() async {
    final prefs = await _prefs;
    return (
      checkedAt: prefs.getInt(_forumCheckedKey) ?? 0,
      changedAt: prefs.getInt(_forumChangedKey) ?? 0,
      announcement: prefs.getInt(_forumAnnouncementKey),
    );
  }

  Future<void> saveForumPosition(ForumAlertPosition? position) async {
    final prefs = await _prefs;
    if (position == null) {
      await prefs.remove(_forumCheckedKey);
      await prefs.remove(_forumChangedKey);
      await prefs.remove(_forumAnnouncementKey);
    } else {
      await prefs.setInt(_forumCheckedKey, position.checkedAt);
      await prefs.setInt(_forumChangedKey, position.changedAt);
      if (position.announcement case final id?) {
        await prefs.setInt(_forumAnnouncementKey, id);
      }
    }
  }

  /// Whether AniX's announcements show on the phone (on by default).
  Future<bool> areAnnouncementsEnabled() async =>
      (await _prefs).getBool(_announcementsKey) ?? true;

  Future<void> setAnnouncementsEnabled(bool value) async =>
      (await _prefs).setBool(_announcementsKey, value);

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Whether Android lets the app post notifications.
  Future<bool> areNotificationsAllowed() async {
    await _ensureInitialized();
    return await _android?.areNotificationsEnabled() ?? false;
  }

  static const _battery = MethodChannel('app.anix.anilist/battery');

  /// Whether Android exempts the app from battery optimization, which can
  /// hold the background check and, on some phones, drop scheduled alerts.
  /// True where it can't tell (tests, other platforms).
  Future<bool> isBatteryUnrestricted() async {
    try {
      return await _battery.invokeMethod<bool>('isUnrestricted') ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  /// Opens Android's list of battery exemptions, where the user finds the app.
  Future<void> requestBatteryUnrestricted() async {
    try {
      await _battery.invokeMethod<bool>('request');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  /// Opens Android's notification settings for the app.
  Future<void> openSystemSettings() async {
    await _ensureInitialized();
    await _android?.openAppNotificationSettings();
  }

  /// Shows a notification now, of AniList's inbox unless [channelId] says
  /// another.
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    String channelId = _inboxChannelId,
  }) async {
    await _ensureInitialized();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
    );
  }

  /// Asks for the notification permission (Android 13+); true when granted.
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  /// Replaces every scheduled alert with [alerts] (shown inexactly, within
  /// the hour after their time, so no exact-alarm permission is needed) and
  /// remembers them for [restoreScheduled].
  Future<void> replaceScheduled(
    List<ScheduledEpisodeAlert> alerts, {
    required String channelName,
    required String channelDescription,
  }) async {
    await _register(alerts, channelName, channelDescription);
    await (await _prefs).setString(
      _scheduledKey,
      jsonEncode({
        'channelName': channelName,
        'channelDescription': channelDescription,
        'alerts': [
          for (final a in alerts)
            {
              'id': a.id,
              'at': a.at.millisecondsSinceEpoch,
              'title': a.title,
              'body': a.body,
            },
        ],
      }),
    );
  }

  /// Registers the remembered alerts again, without any request: Android
  /// drops an app's alarms when it is force-stopped.
  Future<void> restoreScheduled() async {
    final raw = (await _prefs).getString(_scheduledKey);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final list = decoded['alerts'];
      final alerts = [
        if (list is List<dynamic>)
          for (final a in list.whereType<Map<String, dynamic>>())
            if ((a['id'], a['at'], a['title'], a['body']) case (
              final int id,
              final int at,
              final String t,
              final String b,
            ))
              ScheduledEpisodeAlert(
                id: id,
                at: DateTime.fromMillisecondsSinceEpoch(at),
                title: t,
                body: b,
              ),
      ];
      await _register(
        alerts,
        decoded['channelName'] as String? ?? '',
        decoded['channelDescription'] as String? ?? '',
      );
    } catch (_) {
      // A broken record just waits for the next sync.
    }
  }

  Future<void> _register(
    List<ScheduledEpisodeAlert> alerts,
    String channelName,
    String channelDescription,
  ) async {
    await _ensureInitialized();
    await _plugin.cancelAllPendingNotifications();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    for (final alert in alerts) {
      // The plugin refuses a time already past (it may have just aired).
      if (!alert.at.isAfter(DateTime.now())) continue;
      await _plugin.zonedSchedule(
        id: alert.id,
        scheduledDate: tz.TZDateTime.from(alert.at.toUtc(), tz.UTC),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: alert.title,
        body: alert.body,
      );
    }
  }

  Future<void> cancelScheduled() async {
    await _ensureInitialized();
    await _plugin.cancelAllPendingNotifications();
    await (await _prefs).remove(_scheduledKey);
  }

  /// How often the background check runs (Android may defer it while the
  /// phone sleeps).
  static const backgroundInterval = Duration(minutes: 30);

  /// Checks the AniList inbox (and refreshes the episode schedule) every
  /// [backgroundInterval], even with the app closed.
  Future<void> startBackgroundRefresh() => _workmanager.registerPeriodicTask(
    backgroundTask,
    backgroundTask,
    frequency: backgroundInterval,
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );

  Future<void> stopBackgroundRefresh() =>
      _workmanager.cancelByUniqueName(backgroundTask);
}
