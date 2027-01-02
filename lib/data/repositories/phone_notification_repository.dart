import 'package:anix/data/repositories/anix_forum_alert_repository.dart';
import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:anix/data/services/phone_notification_service.dart';

/// What the user made of the offer of phone notifications.
enum PhoneNotificationsAnswer { yes, no, notAsked }

/// Every AniList notification on the phone, on while signed in: episodes
/// on time ([episodes]), the rest of the inbox from a background check
/// ([inbox]) every [PhoneNotificationService.backgroundInterval].
class PhoneNotificationRepository {
  PhoneNotificationRepository({
    required this._service,
    required this.episodes,
    required this.inbox,
    this.forum,
  });

  final PhoneNotificationService _service;
  final EpisodeAlertRepository episodes;
  final InboxAlertRepository inbox;

  /// AniX's own forum, which is not AniList's.
  final AniXForumAlertRepository? forum;

  /// Turns phone notifications on for the signed-in account, unless it turned
  /// them down. Asks for the Android permission the first time only;
  /// afterwards the user changes it from the notification settings, which also
  /// offer to leave battery optimization (never asked for).
  Future<void> activate() async {
    if (await _service.wereTurnedDown()) return;
    if (!await _service.wasPermissionAsked()) {
      await _service.markPermissionAsked();
      await _service.requestPermission();
    }
    await _turnOn();
  }

  Future<void> _turnOn() async {
    await _service.setEnabled(true);
    await _service.startBackgroundRefresh();
  }

  /// What the user said when the app offered them, before [activate]: only a
  /// yes brings Android's prompt up.
  Future<void> answer(PhoneNotificationsAnswer answer) async {
    await _service.markPermissionAsked();
    await _service.saveTurnedDown(answer == PhoneNotificationsAnswer.no);
    if (answer == PhoneNotificationsAnswer.yes) {
      await _service.requestPermission();
    }
  }

  /// Signing out: nothing more reaches the phone for that account.
  Future<void> deactivate() async {
    await _service.setEnabled(false);
    await _service.stopBackgroundRefresh();
    await episodes.clear();
    await inbox.clear();
    await forum?.clear();
  }

  /// Whether AniX's announcements reach this phone; null in a build without
  /// its forum.
  Future<bool?> announcementsEnabled() async =>
      forum?.isAvailable ?? false ? _service.areAnnouncementsEnabled() : null;

  Future<void> setAnnouncementsEnabled(bool value) =>
      _service.setAnnouncementsEnabled(value);

  Future<bool> notificationsAllowed() async =>
      !await _service.wereTurnedDown() &&
      await _service.areNotificationsAllowed();

  /// Whether battery optimization leaves the alerts alone.
  Future<bool> backgroundUnrestricted() => _service.isBatteryUnrestricted();

  Future<void> requestBackgroundUnrestricted() =>
      _service.requestBatteryUnrestricted();

  /// Asks Android again; when it won't show the prompt any more, opens the
  /// app's notification settings instead.
  Future<bool> requestPermission() async {
    await _service.saveTurnedDown(false);
    await _turnOn();
    if (await _service.requestPermission()) return true;
    await _service.openSystemSettings();
    return _service.areNotificationsAllowed();
  }

  /// The periodic background work. While Android shows nothing it asks for
  /// nothing either, and forgets where the inbox was: what came meanwhile
  /// doesn't arrive all at once later.
  Future<void> runBackgroundCheck() async {
    if (!await _service.areNotificationsAllowed()) return inbox.clear();
    try {
      await forum?.check();
    } catch (_) {
      // Its next check tells the same: not worth repeating AniList's now.
    }
    await inbox.check();
    await episodes.syncStored();
  }
}
