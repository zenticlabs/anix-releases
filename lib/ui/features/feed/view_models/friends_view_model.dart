import 'dart:async';

import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/suggested_person.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/user_search_view_model.dart';

/// The friends sheet: everyone the viewer follows, page by page, one search
/// for them and the rest of AniList, and people to follow.
class FriendsViewModel extends PagedViewModel<SocialUserSummary> {
  FriendsViewModel({
    required this._userRepository,
    required this._authViewModel,
    required this._titleIds,
    Duration debounce = const Duration(milliseconds: 600),
  }) : search = UserSearchViewModel(
         userRepository: _userRepository,
         authViewModel: _authViewModel,
         debounce: debounce,
       ) {
    search.addListener(notifyListeners);
    _changes = _userRepository.changes.listen(_onSocialChange);
  }

  final UserRepository _userRepository;
  final AuthViewModel _authViewModel;

  /// The viewer's titles the suggestions start from.
  final List<int> Function() _titleIds;

  final UserSearchViewModel search;
  late final StreamSubscription<SocialChange> _changes;

  String _query = '';

  /// What is being looked for, clean; empty when nothing is.
  String get query => _query;

  void onQueryChanged(String raw) {
    _query = UserSearchViewModel.cleanUsername(raw);
    search.onQueryChanged(raw);
  }

  /// The friends found: those already loaded at once, then the ones AniList
  /// brings.
  List<SocialUserSummary> get foundFriends {
    final wanted = _query.toLowerCase();
    final byId = {
      for (final friend in items)
        if (friend.name.toLowerCase().contains(wanted)) friend.id: friend,
    };
    for (final user in search.results) {
      if (user.isFollowing) byId.putIfAbsent(user.id, () => user);
    }
    return byId.values.toList();
  }

  List<SocialUserSummary> get foundOthers => [
    for (final user in search.results)
      if (!user.isFollowing && !search.isViewer(user)) user,
  ];

  List<SuggestedPerson>? _suggestions;

  /// Null until they are read.
  List<SuggestedPerson>? get suggestions => _suggestions;

  bool _isLoadingSuggestions = false;
  Object? _suggestionsError;
  Object? get suggestionsError => _suggestionsError;

  /// Reads the suggestions the first time they are shown (also the retry).
  Future<void> loadSuggestions() async {
    if (_isLoadingSuggestions || _suggestions != null) return;
    _isLoadingSuggestions = true;
    _suggestionsError = null;
    notifyListeners();
    try {
      _suggestions = await _userRepository.getPeopleOnTitles(
        _titleIds(),
        viewerId: await _viewerId(),
      );
    } catch (e) {
      _suggestionsError = e;
    }
    _isLoadingSuggestions = false;
    notifyListeners();
  }

  final Map<int, bool> _follows = {};
  final Set<int> _togglingIds = {};

  /// Whether the viewer follows [user], with what changed since it was read.
  bool isFollowing(SocialUserSummary user) =>
      _follows[user.id] ?? user.isFollowing;

  Future<void> toggleFollow(SocialUserSummary user) async {
    if (!_togglingIds.add(user.id)) return;
    final before = isFollowing(user);
    _follows[user.id] = !before;
    notifyListeners();
    try {
      _follows[user.id] = await _userRepository.toggleFollow(user.id);
    } catch (_) {
      _follows[user.id] = before;
      rethrow;
    } finally {
      _togglingIds.remove(user.id);
      notifyListeners();
    }
  }

  /// Someone was followed since the list was read.
  bool _isStale = false;

  Future<void> refreshIfStale() async {
    if (_isStale) await load();
  }

  void _onSocialChange(SocialChange change) {
    if (change is! FollowChanged) return;
    _follows[change.userId] = change.isFollowing;
    if (change.isFollowing) {
      _isStale = true;
      notifyListeners();
    } else {
      updateItems(
        (items) => items.where((user) => user.id != change.userId).toList(),
      );
    }
  }

  Future<int> _viewerId() async =>
      _authViewModel.session.userId ??
      await _userRepository.getUserIdByName(_authViewModel.session.username);

  @override
  Future<SocialUsersPage> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) async {
    if (page == 1) _isStale = false;
    return _userRepository.getFollowingUsersPage(
      await _viewerId(),
      page: page,
      forceRefresh: forceRefresh,
      optional: optional,
    );
  }

  @override
  int idOf(SocialUserSummary item) => item.id;

  @override
  void dispose() {
    search.removeListener(notifyListeners);
    search.dispose();
    unawaited(_changes.cancel());
    super.dispose();
  }
}
