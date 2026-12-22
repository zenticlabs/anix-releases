import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// A user's followers and following, paged and loaded on demand per tab.
class UserConnectionsViewModel extends ChangeNotifier with SafeChangeNotifier {
  UserConnectionsViewModel({
    required this._userRepository,
    required this.userId,
    required this._showFollowers,
  });

  final UserRepository _userRepository;
  final int userId;

  bool _showFollowers;
  final _followers = _ConnectionPages();
  final _following = _ConnectionPages();

  _ConnectionPages get _current => _showFollowers ? _followers : _following;

  bool get showFollowers => _showFollowers;
  List<SocialUserSummary> get items => _current.items;
  bool get hasMore => _current.hasMore;
  bool get isLoading => _current.isLoading;
  Object? get error => _current.error;

  /// Loads the next page of the visible tab (also its retry).
  Future<void> loadNextPage() async {
    final followers = _showFollowers;
    final pages = _current;
    if (pages.isLoading || !pages.hasMore) return;
    final reqId = ++pages.requestId;
    pages
      ..isLoading = true
      ..error = null;
    notifyListeners();

    try {
      final nextPage = pages.page + 1;
      final res = followers
          ? await _userRepository.getFollowerUsersPage(userId, page: nextPage)
          : await _userRepository.getFollowingUsersPage(userId, page: nextPage);
      if (reqId != pages.requestId) return;
      pages
        ..items = res.after(pages.items, (user) => user.id)
        ..page = res.currentPage
        ..hasMore = res.hasNextPage;
    } catch (e) {
      if (reqId != pages.requestId) return;
      pages.error = e;
    }
    pages.isLoading = false;
    notifyListeners();
  }

  /// Shows followers or following, loading the first page if needed.
  void switchMode(bool followers) {
    if (_showFollowers == followers) return;
    _showFollowers = followers;
    notifyListeners();
    if (items.isEmpty && hasMore && !isLoading) loadNextPage();
  }
}

class _ConnectionPages {
  List<SocialUserSummary> items = const [];
  int page = 0;
  bool hasMore = true;
  bool isLoading = false;
  Object? error;
  int requestId = 0;
}
