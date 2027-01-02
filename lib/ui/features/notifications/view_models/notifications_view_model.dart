import 'package:anix/data/repositories/notification_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

class NotificationsViewModel extends ChangeNotifier with SafeChangeNotifier {
  NotificationsViewModel({
    required this._notificationRepository,
    required this._authViewModel,
  });

  final NotificationRepository _notificationRepository;
  final AuthViewModel _authViewModel;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  AniListNotificationCategory _selectedCategory =
      AniListNotificationCategory.all;
  AniListNotificationCategory get selectedCategory => _selectedCategory;

  List<AppNotification> _items = const [];
  List<AppNotification> get items => _items;

  int _page = 1;
  bool _hasNextPage = false;
  bool get hasNextPage => _hasNextPage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  Object? _error;
  Object? get error => _error;

  Object? _loadMoreError;
  Object? get loadMoreError => _loadMoreError;

  NotificationPreferences? _preferences;
  NotificationPreferences? get preferences => _preferences;

  bool _isLoadingPreferences = false;
  bool get isLoadingPreferences => _isLoadingPreferences;

  bool _isSavingPreferences = false;
  bool get isSavingPreferences => _isSavingPreferences;

  Object? _preferencesError;
  Object? get preferencesError => _preferencesError;

  int _listRequestId = 0;
  int _unreadRequestId = 0;

  /// Loads an activity a notification points to (for the replies sheet).
  Future<FeedActivityItem?> fetchActivity(int activityId) =>
      _notificationRepository.getActivityById(activityId);

  Future<void> refreshUnreadCount({bool force = false}) async {
    if (!_authViewModel.session.isAuthenticated) return;

    final reqId = ++_unreadRequestId;
    try {
      final count = await _notificationRepository.getUnreadNotificationCount(
        forceRefresh: force,
      );
      if (reqId != _unreadRequestId) return;
      if (_unreadCount != count) {
        _unreadCount = count;
        notifyListeners();
      }
    } catch (_) {
      // Unread count polling should fail silently so tabs remain uninterrupted.
    }
  }

  Future<void> loadNotifications({
    bool force = false,
    bool markAsRead = false,
  }) async {
    if (!_authViewModel.session.isAuthenticated) return;
    if (!force && _isLoading) return;

    final reqId = ++_listRequestId;
    _isLoading = true;
    _isLoadingMore = false;
    _error = null;
    _loadMoreError = null;
    notifyListeners();

    final shouldReset =
        markAsRead && _selectedCategory == AniListNotificationCategory.all;
    final highlightCount = shouldReset ? _unreadCount : 0;

    try {
      final page = await _notificationRepository.getNotifications(
        typeIn: _selectedCategory.apiTypes,
        resetNotificationCount: shouldReset,
        forceRefresh: force || shouldReset,
      );
      if (reqId != _listRequestId) return;

      _items = List<AppNotification>.generate(page.items.length, (index) {
        final item = page.items[index];
        return index < highlightCount ? item.copyWith(isUnread: true) : item;
      }, growable: false);
      _page = page.currentPage;
      _hasNextPage = page.hasNextPage;
      if (shouldReset) {
        _unreadRequestId++;
        _unreadCount = 0;
      }
    } catch (e) {
      if (reqId != _listRequestId) return;
      _error = e;
    } finally {
      if (reqId == _listRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMore() async {
    if (!_authViewModel.session.isAuthenticated ||
        _isLoading ||
        _isLoadingMore ||
        !_hasNextPage) {
      return;
    }

    final reqId = _listRequestId;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final page = await _notificationRepository.getNotifications(
        page: _page + 1,
        typeIn: _selectedCategory.apiTypes,
      );
      if (reqId != _listRequestId) return;
      _items = page.after(_items, (n) => n.id);
      _page = page.currentPage;
      _hasNextPage = page.hasNextPage;
    } catch (e) {
      if (reqId != _listRequestId) return;
      _loadMoreError = e;
    } finally {
      if (reqId == _listRequestId) {
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> setCategory(AniListNotificationCategory category) async {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _items = const [];
    _page = 1;
    _hasNextPage = false;
    notifyListeners();
    await loadNotifications(force: true, markAsRead: _unreadCount > 0);
  }

  Future<void> markAllAsRead() async {
    if (_authViewModel.session.isAuthenticated && _unreadCount > 0) {
      await _notificationRepository.getNotifications(
        perPage: 1,
        resetNotificationCount: true,
        forceRefresh: true,
      );
    }
    _unreadRequestId++;
    _unreadCount = 0;
    _items = _items
        .map((n) => n.isUnread ? n.copyWith(isUnread: false) : n)
        .toList(growable: false);
    notifyListeners();
  }

  Future<void> loadPreferences({bool force = false}) async {
    if (!_authViewModel.session.isAuthenticated) return;
    if (!force && (_isLoadingPreferences || _preferences != null)) return;

    _isLoadingPreferences = true;
    _preferencesError = null;
    notifyListeners();

    try {
      _preferences = await _notificationRepository.getNotificationPreferences(
        forceRefresh: force,
      );
    } catch (e) {
      _preferencesError = e;
    } finally {
      _isLoadingPreferences = false;
      notifyListeners();
    }
  }

  Future<void> toggleAiringNotifications(bool enabled) =>
      updatePreferences(airing: enabled);

  Future<void> toggleNotificationOptions(Map<String, bool> updates) =>
      updatePreferences(options: updates);

  /// Changes only what it is given, in one request.
  Future<void> updatePreferences({
    bool? airing,
    Map<String, bool> options = const {},
  }) async {
    final current = _preferences;
    if (current == null || _isSavingPreferences) return;
    if (airing == null && options.isEmpty) return;
    await _savePreferences(
      current.copyWith(
        airingNotifications: airing,
        options: {...current.options, ...options},
      ),
    );
  }

  Future<void> _savePreferences(NotificationPreferences optimistic) async {
    final previous = _preferences;
    if (!_authViewModel.session.isAuthenticated || previous == null) return;

    _preferences = optimistic;
    _isSavingPreferences = true;
    notifyListeners();

    try {
      _preferences = await _notificationRepository
          .updateNotificationPreferences(
            airingNotifications: optimistic.airingNotifications,
            options: optimistic.options,
          );
    } catch (_) {
      _preferences = previous;
      rethrow;
    } finally {
      _isSavingPreferences = false;
      notifyListeners();
    }
  }

  void clear() {
    _unreadRequestId++;
    _listRequestId++;
    _unreadCount = 0;
    _items = const [];
    _page = 1;
    _hasNextPage = false;
    _isLoading = false;
    _isLoadingMore = false;
    _error = null;
    _loadMoreError = null;
    _preferences = null;
    _isLoadingPreferences = false;
    _isSavingPreferences = false;
    _preferencesError = null;
    notifyListeners();
  }
}
