import 'dart:async';

import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/domain/utils/forum_front.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';
import 'package:flutter/foundation.dart';

/// AniList's whole forum, the other half of the Feed tab, page by page.
class ForumHomeViewModel extends PagedViewModel<ForumThread> {
  ForumHomeViewModel({required this._repository, this._preferences}) {
    _changes = _repository.changes.listen((thread) {
      if (_news case final news?) _news = thread.updatedIn(news);
      updateItems(thread.updatedIn);
    });
    _follows = _repository.follows.listen(_applyFollow);
  }

  /// How long what is shown stays as it is when the forum is opened again.
  static const Duration _staleAfter = Duration(minutes: 5);

  final ForumRepository _repository;
  final FeedPreferencesRepository? _preferences;
  late final StreamSubscription<ForumThread> _changes;
  late final StreamSubscription<ForumFollow> _follows;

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
    _applyNews();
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

  /// Whether only the threads the viewer follows show.
  bool _onlyFollowed = false;
  bool get onlyFollowed => _onlyFollowed;

  /// One followed now is asked for the next time the list comes on screen.
  void _applyFollow(ForumFollow follow) {
    if (_news case final news?) _news = follow.updatedIn(news);
    if (_onlyFollowed && follow.isFollowed) _loadedAt = null;
    updateItems(
      (items) => [
        for (final thread in follow.updatedIn(items))
          if (!_onlyFollowed ||
              follow.isFollowed ||
              thread.id != follow.threadId)
            thread,
      ],
    );
  }

  String _search = '';
  String get search => _search;

  /// Whether the list is only part of the forum.
  bool get isFiltered =>
      _category != null || _onlyFollowed || _search.isNotEmpty;

  /// How many filters are on: the search and the category have their own
  /// place on the page.
  int get filterCount => _onlyFollowed ? 1 : 0;

  /// What the list shows: the episodes have their own place on the page, but a
  /// search and what the viewer follows leave nothing out.
  List<ForumThread> get threads => isFiltered
      ? items
      : [
          for (final thread in items)
            if (!thread.isRelease) thread,
        ];

  /// What is on top: from the last time the whole forum came by its latest
  /// answers.
  ForumFront _front = ForumFront.empty;
  ForumFront get front => _front;

  /// The list as it is now, when it came while an older one was on screen: what is there stays where it is until the person asks for this
  /// or comes back.
  List<ForumThread>? _news;
  bool get hasNews => _news != null;

  int _edition = 0;

  /// Changes when [showNews] brings another list.
  int get edition => _edition;

  void showNews() {
    if (_applyNews()) notifyListeners();
  }

  bool _applyNews() {
    final news = _news;
    if (news == null) return false;
    _news = null;
    _edition++;
    if (_isWhole) _front = ForumFront.of(news, now: DateTime.now());
    updateItems((items) => _joined(news, items));
    return true;
  }

  bool get _isWhole => _sort == ForumThreadSort.recent && !isFiltered;

  @override
  List<ForumThread> firstPage(
    List<ForumThread> fresh, {
    required bool isAsked,
  }) {
    _loadedAt = DateTime.now();
    final shown = items;
    final isSame = _isSame(shown, fresh);
    if (isAsked || shown.isEmpty || isSame) {
      _news = null;
      if (_isWhole) _front = ForumFront.of(fresh, now: _loadedAt!);
      return isSame ? _joined(fresh, shown) : fresh;
    }
    _news = fresh;
    final byId = {for (final thread in fresh) thread.id: thread};
    return [
      for (final thread in shown) byId.remove(thread.id) ?? thread,
      ...byId.values,
    ];
  }

  /// [first], then what [rest] has besides.
  static List<ForumThread> _joined(
    List<ForumThread> first,
    List<ForumThread> rest,
  ) {
    final ids = {for (final thread in first) thread.id};
    return [
      ...first,
      for (final thread in rest)
        if (!ids.contains(thread.id)) thread,
    ];
  }

  static bool _isSame(List<ForumThread> shown, List<ForumThread> fresh) =>
      listEquals(
        [for (final t in shown.take(fresh.length)) (t.id, t.repliedAt)],
        [for (final t in fresh) (t.id, t.repliedAt)],
      );

  Future<void> show({
    required ForumThreadSort sort,
    required ForumCategory? category,
    bool onlyFollowed = false,
  }) async {
    if (sort == _sort &&
        category == _category &&
        onlyFollowed == _onlyFollowed) {
      return;
    }
    _sort = sort;
    _category = category;
    _onlyFollowed = onlyFollowed;
    _news = null;
    await startOver();
  }

  /// Only when the person confirms it: every search is a request.
  Future<void> searchFor(String text) async {
    final search = text.trim();
    if (search == _search) return;
    _search = search;
    _news = null;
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
    if (items.isEmpty && !isFiltered) unawaited(showSaved());
    await load();
  }

  /// What the forum opened with last time, until the fresh threads arrive.
  /// Read ahead (no request), so that the first visit isn't empty.
  Future<void> showSaved() async {
    if (_loadedAt != null || items.isNotEmpty || isFiltered) return;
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
  }) => _repository.getThreads(
    sort: _sort,
    category: _category,
    search: _search,
    onlyFollowed: _onlyFollowed,
    page: page,
    forceRefresh: forceRefresh,
    optional: optional,
  );

  @override
  int idOf(ForumThread item) => item.id;

  @override
  void dispose() {
    unawaited(_changes.cancel());
    unawaited(_follows.cancel());
    super.dispose();
  }
}
