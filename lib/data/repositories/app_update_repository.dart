import 'package:anix/data/services/app_update_service.dart';
import 'package:anix/domain/models/app_update.dart';

/// Finds a newer published version, installs it (or has Google Play do it, in
/// the build it distributes) and remembers when the user put one off.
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
    return latest.versionCode > installed.versionCode ? latest : null;
  }

  /// Whether to bring [update] up on its own (not put off recently).
  Future<bool> shouldPrompt(AppUpdate update) =>
      _shouldPrompt(update.versionCode);

  Future<bool> _shouldPrompt(int versionCode) async {
    final postponed = await _service.postponed();
    if (postponed == null || postponed.versionCode != versionCode) {
      return true;
    }
    return _now().difference(postponed.at) >= remindAfter;
  }

  /// Google Play's newer version, unless put off recently.
  Future<int?> storeVersionToOffer() async {
    final version = await _service.storeVersion();
    if (version == null || !await _shouldPrompt(version)) return null;
    return version;
  }

  /// Opens Google Play's update screen; a refusal puts [versionCode] off.
  Future<void> openStoreUpdate(int versionCode) async {
    if (await _service.openStoreUpdate()) return;
    await _service.savePostponed(versionCode, _now());
  }

  Future<void> postpone(AppUpdate update) =>
      _service.savePostponed(update.versionCode, _now());

  Future<void> install(
    AppUpdate update, {
    required void Function(double progress) onProgress,
  }) => _service.downloadAndInstall(update, onProgress: onProgress);
}
