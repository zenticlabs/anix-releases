import 'package:anix/core/config/app_config.dart';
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
    this._asksForBattery = !AppConfig.isPlayStore,
  });

  final PhoneNotificationService _service;
  final EpisodeAlertRepository episodes;
  final InboxAlertRepository inbox;

  /// Whether turning alerts on also asks to leave battery optimization.
  /// Google Play doesn't allow that prompt; the settings still offer it.
  final bool _asksForBattery;

  /// Turns phone notifications on for the signed-in account. Asks for the
  /// Android permission the first time only (and, once granted, to leave
  /// battery optimization so alerts aren't dropped); afterwards the user
  /// changes both from the notification settings screen.
  Future<void> activate() async {
    if (!await _service.wasPermissionAsked()) {
      await _service.markPermissionAsked();
      if (await _service.requestPermission() &&
          _asksForBattery &&
          !await _service.isBatteryUnrestricted()) {
        await _service.requestBatteryUnrestricted();
      }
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
