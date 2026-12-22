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

  /// False when a store updates the app: only [installed] is read then.
  final bool updatesItself;

  static const checkInterval = Duration(hours: 6);

  InstalledVersion? _installed;
  InstalledVersion? get installed => _installed;

  AppUpdate? _available;
  AppUpdate? get available => _available;

  /// Set when [available] should come up by itself; the view clears it
  /// with [markPrompted] once shown.
  bool _promptPending = false;
  bool get promptPending => _promptPending;

  /// Download progress (0–1) while installing, null otherwise.
  double? _progress;
  double? get progress => _progress;
  bool _installing = false;

  Object? _error;
  Object? get error => _error;

  DateTime? _checkedAt;
  bool _checking = false;
  int _requestId = 0;

  /// Looks for a newer version, at most once per [checkInterval] unless
  /// [force]d.
  Future<void> check({bool force = false}) async {
    final checkedAt = _checkedAt;
    if (_checking || _installing) return;
    if (!force &&
        checkedAt != null &&
        _now().difference(checkedAt) < checkInterval) {
      return;
    }
    _checking = true;
    final id = ++_requestId;
    try {
      final installed = _installed ??= await _repository.installedVersion();
      if (installed == null) return;
      if (!updatesItself) {
        _checkedAt = _now();
        notifyListeners();
        return;
      }
      final update = await _repository.newerThan(installed);
      if (id != _requestId) return;
      _checkedAt = _now();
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
