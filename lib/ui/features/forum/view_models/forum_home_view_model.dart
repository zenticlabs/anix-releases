import 'dart:async';

import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/domain/utils/forum_front.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// AniList's whole forum, the other half of the Feed tab, page by page.
class ForumHomeViewModel extends PagedViewModel<ForumThread> {
  ForumHomeViewModel({required this._repository, this._preferences}) {
    _changes = _repository.changes.listen(
      (thread) => updateItems(thread.updatedIn),
    );
  }

  /// How long what is shown stays as it is when the forum is opened again.
  static const Duration _staleAfter = Duration(minutes: 5);

  final ForumRepository _repository;
  final FeedPreferencesRepository? _preferences;
  late final StreamSubscription<ForumThread> _changes;

  SocialPage _page = SocialPage.feed;

  /// What the Feed tab shows.
  SocialPage get page => _page;

  /// Whether it is one of the forums.
  bool get isOpen => _page != SocialPage.feed;

  /// The forum the title "Forum" goes to: the last one seen.
  SocialPage _lastForum = SocialPage.aniListForum;
  SocialPage get lastForum => _lastForum;

  Future<void>? _restoring;

  /// Goes back to what the tab showed last time. A build without AniX's
  /// forum ([hasAniXForum]) opens AniList's in its place.
  Future<void> restore({bool hasAniXForum = false}) =>
      _restoring ??= _restore(hasAniXForum);

  Future<void> _restore(bool hasAniXForum) async {
    final saved = await _preferences?.loadSocialPage() ?? SocialPage.feed;
    if (saved == SocialPage.feed || isOpen) return;
    _page = saved == SocialPage.aniXForum && !hasAniXForum
        ? SocialPage.aniListForum
        : saved;
    _lastForum = _page;
    notifyListeners();
  }

  void open(SocialPage page) {
    if (page == _page) return;
    _page = page;
    if (isOpen) _lastForum = page;
    notifyListeners();
    unawaited(_preferences?.saveSocialPage(page));
  }

  ForumThreadSort _sort = ForumThreadSort.recent;
  ForumThreadSort get sort => _sort;

  /// Null for all of them.
  ForumCategory? _category;
  ForumCategory? get category => _category;

  String _search = '';
  String get search => _search;

  /// Whether the list is only part of the forum.
  bool get isFiltered => _category != null || _search.isNotEmpty;

  /// What is on top: from the last time the whole forum came by its latest
  /// answers.
  ForumFront _front = ForumFront.empty;
  ForumFront get front => _front;

  Future<void> show({
    required ForumThreadSort sort,
    required ForumCategory? category,
  }) async {
    if (sort == _sort && category == _category) return;
    _sort = sort;
    _category = category;
    await startOver();
  }

  /// Only when the person confirms it: every search is a request.
  Future<void> searchFor(String text) async {
    final search = text.trim();
    if (search == _search) return;
    _search = search;
    await startOver();
  }

  DateTime? _loadedAt;

  /// Called whenever the forum comes on screen.
  Future<void> refreshIfStale() async {
    final loadedAt = _loadedAt;
    if (isLoading ||
        loadedAt != null && DateTime.now().difference(loadedAt) < _staleAfter) {
      return;
    }
    if (items.isEmpty && !isFiltered) unawaited(_showSaved());
    await load();
  }

  /// What the forum opened with last time, until the fresh threads arrive.
  Future<void> _showSaved() async {
    final saved = await _repository.savedThreads();
    if (saved == null || _loadedAt != null || items.isNotEmpty || isFiltered) {
      return;
    }
    _front = ForumFront.of(saved.items, now: DateTime.now());
    updateItems((_) => saved.items);
  }

  @override
  Future<ForumThreadPage> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) async {
    final isWhole = _sort == ForumThreadSort.recent && !isFiltered;
    final result = await _repository.getThreads(
      sort: _sort,
      category: _category,
      search: _search,
      page: page,
      forceRefresh: forceRefresh,
      optional: optional,
    );
    if (page == 1) {
      _loadedAt = DateTime.now();
      if (isWhole) _front = ForumFront.of(result.items, now: _loadedAt!);
    }
    return result;
  }

  @override
  int idOf(ForumThread item) => item.id;

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
