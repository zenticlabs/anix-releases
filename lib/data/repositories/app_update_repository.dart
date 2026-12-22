import 'package:anix/data/services/app_update_service.dart';
import 'package:anix/domain/models/app_update.dart';

/// Updates for installs shared outside a store: finds a newer published
/// version, installs it and remembers when the user put one off.
class AppUpdateRepository {
  AppUpdateRepository({required this._service, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppUpdateService _service;
  final DateTime Function() _now;

  /// A postponed version is offered again after this long.
  static const remindAfter = Duration(hours: 24);

  Future<InstalledVersion?> installedVersion() => _service.installedVersion();

  /// The published version when it's newer than [installed], else null.
  Future<AppUpdate?> newerThan(InstalledVersion installed) async {
    final latest = await _service.fetchLatest();
    if (latest == null || latest.versionCode <= installed.versionCode) {
      return null;
    }
    return latest;
  }

  /// Whether to bring [update] up on its own (not put off recently).
  Future<bool> shouldPrompt(AppUpdate update) async {
    final postponed = await _service.postponed();
    if (postponed == null || postponed.versionCode != update.versionCode) {
      return true;
    }
    return _now().difference(postponed.at) >= remindAfter;
  }

  Future<void> postpone(AppUpdate update) =>
      _service.savePostponed(update.versionCode, _now());

  Future<void> install(
    AppUpdate update, {
    required void Function(double progress) onProgress,
  }) => _service.downloadAndInstall(update, onProgress: onProgress);
}
