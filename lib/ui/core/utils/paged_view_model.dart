import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// A list AniList gives page by page, continued by scrolling or a button.
abstract class PagedViewModel<T extends Object> extends ChangeNotifier
    with SafeChangeNotifier {
  /// How long scrolling waits after a page was skipped for lack of quota.
  static const Duration autoLoadPause = Duration(seconds: 10);

  List<T> _items = const [];
  List<T> get items => _items;

  int _page = 0;
  bool _hasNextPage = false;
  bool get hasNextPage => _hasNextPage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Object? _error;
  Object? get error => _error;

  int _requestId = 0;
  DateTime? _autoPausedAt;

  /// What loads now, or loaded last.
  Future<void> _loading = Future.value();

  @protected
  Future<AniListPage<T>> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  });

  @protected
  int idOf(T item);

  /// The items to show once the first page came with [fresh] ones; [isAsked]
  /// when the person asked for them by pulling.
  @protected
  List<T> firstPage(List<T> fresh, {required bool isAsked}) => fresh;

  /// Changes items already shown.
  @protected
  void updateItems(List<T> Function(List<T> items) update) {
    _items = update(_items);
    notifyListeners();
  }

  Future<void> load({bool forceRefresh = false}) =>
      _fetch(page: 1, forceRefresh: forceRefresh);

  /// Loads another list from its start, such as the same in another order.
  @protected
  Future<void> startOver() {
    _items = const [];
    _hasNextPage = false;
    return _fetch(page: 1);
  }

  /// The next page; [auto] when scrolling asked for it, so it is skipped
  /// rather than queued when the quota is tight. While something loads it only
  /// waits for that.
  Future<void> loadMore({bool auto = false}) async {
    if (_isLoading) return _loading;
    if (!_hasNextPage) return;
    if (auto) {
      final pausedAt = _autoPausedAt;
      // After an error only the button tries again.
      if (_error != null ||
          pausedAt != null &&
              DateTime.now().difference(pausedAt) < autoLoadPause) {
        return;
      }
    }
    await _fetch(page: _page + 1, optional: auto);
  }

  /// Loads page after page while [wants] more, until the last or an error.
  @protected
  Future<void> loadMoreWhile(bool Function() wants) async {
    while (_error == null && _hasNextPage && !isDisposed && wants()) {
      await loadMore();
    }
  }

  Future<void> _fetch({
    required int page,
    bool forceRefresh = false,
    bool optional = false,
  }) {
    final requestId = ++_requestId;
    final loading = _load(
      requestId,
      page: page,
      forceRefresh: forceRefresh,
      optional: optional,
    );
    // A listener may have started another meanwhile.
    if (requestId == _requestId) _loading = loading;
    return loading;
  }

  Future<void> _load(
    int requestId, {
    required int page,
    required bool forceRefresh,
    required bool optional,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await fetchPage(
        page,
        forceRefresh: forceRefresh,
        optional: optional,
      );
      if (requestId != _requestId) return;
      _page = page;
      _items = page == 1
          ? firstPage(result.items, isAsked: forceRefresh)
          : result.after(_items, idOf);
      _hasNextPage = result.hasNextPage;
      _autoPausedAt = null;
    } catch (e) {
      if (requestId != _requestId) return;
      if (optional &&
          e is AniListException &&
          e.code == AniListErrorCode.rateLimited) {
        _autoPausedAt = DateTime.now();
      } else {
        _error = e;
      }
    }
    _isLoading = false;
    notifyListeners();
  }
}
