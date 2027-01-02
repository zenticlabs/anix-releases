import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/app_update_repository.dart';
import 'package:anix/domain/models/app_update.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// App-wide: the installed version and a newer published one, checked at
/// launch and when the app comes back after [checkInterval].
class AppUpdateViewModel extends ChangeNotifier with SafeChangeNotifier {
  AppUpdateViewModel({
    required this._repository,
    this.updatesItself = !AppConfig.isPlayStore,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AppUpdateRepository _repository;
  final DateTime Function() _now;

  /// False when Google Play updates the app: a newer version is offered by
  /// the store's own screen ([openStoreUpdate]), and [available] stays null.
  final bool updatesItself;

  static const checkInterval = Duration(hours: 6);

  /// The least between two looks when the first one failed.
  static const retryInterval = Duration(minutes: 10);

  InstalledVersion? _installed;
  InstalledVersion? get installed => _installed;

  AppUpdate? _available;
  AppUpdate? get available => _available;

  /// Set when a newer version should come up by itself; the view clears it
  /// with [markPrompted] once shown.
  bool _promptPending = false;
  bool get promptPending => _promptPending;

  /// The newer version Google Play has, when [updatesItself] is false.
  int? _storeVersion;

  /// Download progress (0–1) while installing, null otherwise.
  double? _progress;
  double? get progress => _progress;
  bool _installing = false;

  Object? _error;
  Object? get error => _error;

  /// When to look again; null before the first time.
  DateTime? _nextCheck;
  bool _checking = false;

  /// Looks for a newer version, at most once per [checkInterval]. One that
  /// fails leaves what was known.
  Future<void> check() async {
    if (_checking || _installing) return;
    final next = _nextCheck;
    if (next != null && _now().isBefore(next)) return;
    _checking = true;
    _nextCheck = _now().add(retryInterval);
    try {
      final installed = _installed ??= await _repository.installedVersion();
      if (installed == null) return;
      if (!updatesItself) {
        _storeVersion = await _repository.storeVersionToOffer();
        _promptPending = _storeVersion != null;
        _nextCheck = _now().add(checkInterval);
        notifyListeners();
        return;
      }
      final update = await _repository.newerThan(installed);
      _nextCheck = _now().add(checkInterval);
      _available = update;
      _promptPending = update != null && await _repository.shouldPrompt(update);
      notifyListeners();
    } catch (e) {
      debugPrint('Update check failed: $e');
    } finally {
      _checking = false;
    }
  }

  void markPrompted() => _promptPending = false;

  /// Google Play's update screen, over the app.
  Future<void> openStoreUpdate() async {
    final version = _storeVersion;
    if (version == null) return;
    try {
      await _repository.openStoreUpdate(version);
    } catch (e) {
      // Offered again by a later check.
      debugPrint('Store update failed: $e');
    }
  }

  /// "Later": not brought up again for a while (still in Settings).
  Future<void> postpone() async {
    final update = _available;
    if (update == null) return;
    try {
      await _repository.postpone(update);
    } catch (_) {}
  }

  /// Downloads the update and opens Android's installer, which replaces
  /// the app (this process ends there when the user confirms).
  Future<void> install() async {
    final update = _available;
    if (update == null || _installing) return;
    _installing = true;
    _progress = 0;
    _error = null;
    notifyListeners();
    try {
      await _repository.install(
        update,
        onProgress: (value) {
          _progress = value;
          notifyListeners();
        },
      );
    } catch (e) {
      _error = e;
    } finally {
      _installing = false;
      _progress = null;
      notifyListeners();
    }
  }
}
