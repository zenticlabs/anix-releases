import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// The AniList account settings shown in Settings (score format, titles,
/// names, adult content). Changes show at once and are saved one request
/// at a time, the latest wins. They change what AniList answers with, so
/// the app reloads its data once Settings closes ([takeNeedsReload]).
class AccountOptionsViewModel extends ChangeNotifier with SafeChangeNotifier {
  AccountOptionsViewModel({
    required this._repository,
    required AuthViewModel authViewModel,
  }) : _auth = authViewModel;

  final AccountOptionsRepository _repository;
  final AuthViewModel _auth;

  /// Whether this build can show adult titles at all.
  bool get allowsAdult => _repository.allowsAdult;

  /// What the screens show: the last saved options with the user's newest
  /// change on top; null until loaded.
  AccountOptions? get options => _options;
  AccountOptions? _options;

  /// What AniList last confirmed.
  AccountOptions? _confirmed;

  Object? _error;
  Object? get error => _error;

  Future<void>? _loading;
  Future<void>? _saving;
  bool _needsReload = false;
  int _requestId = 0;

  /// Joins the load already running, if any: whoever waits for this one
  /// needs its answer.
  Future<void> load({bool force = false}) async {
    if (!_auth.session.isAuthenticated) return;
    if (_saving != null || (_options != null && !force)) return;
    await (_loading ??= _load(force));
  }

  Future<void> _load(bool force) async {
    final id = ++_requestId;
    _error = null;
    notifyListeners();
    try {
      final loaded = await _repository.load(forceRefresh: force);
      if (id != _requestId) return;
      _options = _confirmed = loaded;
      _auth.syncScoreFormat(loaded.scoreFormat);
    } catch (e) {
      if (id != _requestId) return;
      _error = e;
    } finally {
      _loading = null;
      notifyListeners();
    }
  }

  /// Shows [change] at once and saves it. Throws when saving fails (the
  /// options go back to what AniList has); while a save is on the wire,
  /// newer changes wait and go in one request after it.
  Future<void> update(AccountOptions Function(AccountOptions) change) async {
    final current = _options;
    if (current == null) return;
    final next = change(current);
    if (next == current) return;
    _options = next;
    notifyListeners();
    if (_saving != null) return;
    ++_requestId;
    await (_saving = _save());
  }

  Future<void> _save() async {
    try {
      while (_options != _confirmed) {
        final target = _options!;
        final saved = await _repository.update(_confirmed!, target);
        _confirmed = saved;
        _auth.syncScoreFormat(saved.scoreFormat);
        _needsReload = true;
        if (_options == target) _options = saved;
      }
    } catch (_) {
      _options = _confirmed;
      rethrow;
    } finally {
      _saving = null;
      notifyListeners();
    }
  }

  /// Whether a change was saved since the last call, once a save on its way
  /// has ended: the app's data still uses the old titles, names or scores.
  Future<bool> takeNeedsReload() async {
    try {
      await _saving;
    } catch (_) {
      // Whoever asked for the change is told.
    }
    final needed = _needsReload && !isDisposed;
    _needsReload = false;
    return needed;
  }
}
