import 'package:anix/data/repositories/episode_alert_repository.dart';
import 'package:anix/data/repositories/inbox_alert_repository.dart';
import 'package:anix/data/services/phone_notification_service.dart';

/// Every AniList notification on the phone, on while signed in: episodes
/// on time ([episodes]), the rest of the inbox from a background check
/// ([inbox]) every [PhoneNotificationService.backgroundInterval].
class PhoneNotificationRepository {
  PhoneNotificationRepository({
    required this._service,
    required this.episodes,
    required this.inbox,
  });

  final PhoneNotificationService _service;
  final EpisodeAlertRepository episodes;
  final InboxAlertRepository inbox;

  /// Turns phone notifications on for the signed-in account. Asks for the
  /// Android permission the first time only; afterwards the user changes it
  /// from the notification settings, which also offer to leave battery
  /// optimization (never asked for).
  Future<void> activate() async {
    if (!await _service.wasPermissionAsked()) {
      await _service.markPermissionAsked();
      await _service.requestPermission();
    }
    await _service.setEnabled(true);
    await _service.startBackgroundRefresh();
  }

  /// Signing out: nothing more reaches the phone for that account.
  Future<void> deactivate() async {
    await _service.setEnabled(false);
    await _service.stopBackgroundRefresh();
    await episodes.clear();
    await inbox.clear();
  }

  Future<bool> notificationsAllowed() => _service.areNotificationsAllowed();

  /// Whether battery optimization leaves the alerts alone.
  Future<bool> backgroundUnrestricted() => _service.isBatteryUnrestricted();

  Future<void> requestBackgroundUnrestricted() =>
      _service.requestBatteryUnrestricted();

  /// Asks Android again; when it won't show the prompt any more, opens the
  /// app's notification settings instead.
  Future<bool> requestPermission() async {
    if (await _service.requestPermission()) return true;
    await _service.openSystemSettings();
    return _service.areNotificationsAllowed();
  }

  /// The periodic background work.
  Future<void> runBackgroundCheck() async {
    await inbox.check();
    await episodes.syncStored();
  }
}
