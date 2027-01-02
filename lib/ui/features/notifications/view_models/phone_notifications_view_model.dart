import 'dart:async';

import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:flutter/foundation.dart';

/// Phone notifications for the signed-in account: on once [start]ed, they
/// follow the anime list (episode alerts), the account's AniList settings
/// (its "new episodes" switch) and what the app already showed of the inbox.
class PhoneNotificationsViewModel extends ChangeNotifier
    with SafeChangeNotifier {
  PhoneNotificationsViewModel({
    required this._repository,
    required this._myListViewModel,
    required this._notificationsViewModel,
  });

  final PhoneNotificationRepository _repository;
  final MyListViewModel _myListViewModel;
  final NotificationsViewModel _notificationsViewModel;

  /// Whether Android lets the app post notifications (true until checked).
  bool _allowed = true;
  bool get allowed => _allowed;

  /// Whether battery optimization leaves the alerts alone (true until
  /// checked).
  bool _backgroundUnrestricted = true;
  bool get backgroundUnrestricted => _backgroundUnrestricted;

  bool? _announcements;

  /// Whether AniX's announcements reach this phone; null until known and in a
  /// build without its forum.
  bool? get announcements => _announcements;

  Future<void> loadAnnouncements() async {
    try {
      _announcements = await _repository.announcementsEnabled();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setAnnouncements(bool value) async {
    final before = _announcements;
    _announcements = value;
    notifyListeners();
    try {
      await _repository.setAnnouncementsEnabled(value);
    } catch (_) {
      _announcements = before;
      notifyListeners();
    }
  }

  bool _started = false;
  List<MediaListEntry>? _syncedEntries;
  bool? _airingSetting;
  bool _syncing = false;
  bool _syncAgain = false;

  /// Turns phone notifications on (asking for the permission the first
  /// time) and follows the list and the AniList settings from now on. Right
  /// after the app offered them, with the [answer].
  Future<void> start({PhoneNotificationsAnswer? answer}) async {
    if (_started) return;
    _started = true;
    _myListViewModel.addListener(_onListChanged);
    _notificationsViewModel.addListener(_onInboxChanged);
    try {
      if (answer != null) await _repository.answer(answer);
      await _repository.activate();
      await refreshAllowed();
    } catch (e) {
      debugPrint('Phone notifications start failed: $e');
    }
    _onListChanged();
    _onInboxChanged();
  }

  /// Re-reads the notification permission and the battery exemption (both
  /// may change in Android's settings).
  Future<void> refreshAllowed() async {
    try {
      final allowed = await _repository.notificationsAllowed();
      final unrestricted = await _repository.backgroundUnrestricted();
      if (allowed == _allowed && unrestricted == _backgroundUnrestricted) {
        return;
      }
      _setAllowed(allowed);
      _backgroundUnrestricted = unrestricted;
      notifyListeners();
    } catch (_) {}
  }

  /// Opens Android's prompt to exempt the app from battery optimization;
  /// [refreshAllowed] on resume picks up the answer.
  Future<void> allowBackground() async {
    try {
      await _repository.requestBackgroundUnrestricted();
    } catch (_) {}
  }

  /// Asks Android for the permission again (or opens its settings).
  Future<void> requestPermission() async {
    try {
      _setAllowed(await _repository.requestPermission());
      notifyListeners();
    } catch (_) {}
  }

  void _setAllowed(bool allowed) {
    // Notes where the inbox is: what comes from now on is told.
    if (allowed && !_allowed) {
      unawaited(_repository.inbox.check().catchError((_) {}));
    }
    _allowed = allowed;
  }

  void _onListChanged() {
    if (!_started || !_myListViewModel.hasLoadedType(MediaType.anime)) return;
    final entries = _myListViewModel.entriesFor(MediaType.anime);
    if (identical(entries, _syncedEntries)) return;
    unawaited(_sync());
  }

  void _onInboxChanged() {
    if (!_started) return;
    final airing = _notificationsViewModel.preferences?.airingNotifications;
    if (airing != null && airing != _airingSetting) {
      _airingSetting = airing;
      unawaited(_followAiringSetting(airing));
    }
    final items = _notificationsViewModel.items;
    if (items.isNotEmpty) {
      final newest = items.map((n) => n.id).reduce((a, b) => a > b ? a : b);
      unawaited(_repository.inbox.markSeen(newest).catchError((_) {}));
    }
  }

  Future<void> _followAiringSetting(bool enabled) async {
    try {
      await _repository.episodes.setAiringEnabled(enabled);
      if (enabled) await _sync(force: true);
    } catch (e) {
      debugPrint('Phone notifications airing setting failed: $e');
    }
  }

  /// One sync at a time: list changes meanwhile run one more afterwards.
  Future<void> _sync({bool force = false}) async {
    if (!_myListViewModel.hasLoadedType(MediaType.anime)) return;
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _syncAgain = false;
        final entries = _myListViewModel.entriesFor(MediaType.anime);
        _syncedEntries = entries;
        try {
          await _repository.episodes.syncWatching(entries, force: force);
        } catch (e) {
          debugPrint('Episode alerts sync failed: $e');
        }
      } while (_syncAgain && _started);
    } finally {
      _syncing = false;
    }
  }

  /// Signing out stops the previous account's notifications.
  Future<void> signedOut() async {
    if (!_started) return;
    _started = false;
    _myListViewModel.removeListener(_onListChanged);
    _notificationsViewModel.removeListener(_onInboxChanged);
    _syncedEntries = null;
    _airingSetting = null;
    try {
      await _repository.deactivate();
    } catch (_) {}
  }

  @override
  void dispose() {
    if (_started) {
      _myListViewModel.removeListener(_onListChanged);
      _notificationsViewModel.removeListener(_onInboxChanged);
    }
    super.dispose();
  }
}
