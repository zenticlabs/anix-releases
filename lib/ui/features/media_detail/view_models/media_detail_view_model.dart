import 'dart:async';

import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/data/repositories/streaming_link_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

class MediaDetailViewModel extends ChangeNotifier with SafeChangeNotifier {
  MediaDetailViewModel({
    required this._mediaRepository,
    this._userRepository,
    ReviewRepository? reviewRepository,
    this._forumRepository,
    this._streamingLinks,
    required this._authViewModel,
    required Media initialMedia,
  }) : _media = initialMedia {
    _reviewChanges = reviewRepository?.changes.listen((review) {
      final before = _reviews;
      if (!before.any((r) => r.id == review.id)) return;
      _reviews = review.updatedIn(before);
      notifyListeners();
    });
    _threadChanges = _forumRepository?.changes.listen((thread) {
      _threads = thread.updatedIn(_threads);
      notifyListeners();
    });
  }

  final MediaRepository _mediaRepository;
  final UserRepository? _userRepository;
  final ForumRepository? _forumRepository;
  final StreamingLinkRepository? _streamingLinks;
  final AuthViewModel _authViewModel;

  Media _media;
  Media get media => _media;

  StreamSubscription<MediaReview>? _reviewChanges;
  StreamSubscription<ForumThread>? _threadChanges;

  /// The best liked reviews, with the viewer's votes counted.
  List<MediaReview> _reviews = const [];
  List<MediaReview> get reviews => _reviews;

  List<FollowingMediaEntry> _followingEntries = const [];
  List<FollowingMediaEntry> get followingEntries => _followingEntries;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Whether the full details arrived: until then [media] is the summary the
  /// screen was opened with, so what it lacks isn't known to be missing.
  bool _hasDetails = false;
  bool get hasDetails => _hasDetails;

  bool? _isFavourite;

  /// Whether it is one of the viewer's favourites; null until known.
  bool? get isFavourite => _isFavourite;

  bool _isSavingFavourite = false;

  /// Counts the viewer's changes, so details asked for before one don't
  /// bring the old answer back.
  int _favouriteEdits = 0;

  Object? _error;
  Object? get error => _error;

  int _requestId = 0;

  Future<void> loadDetails({bool forceRefresh = false}) async {
    final requestId = ++_requestId;
    final favouriteEdits = _favouriteEdits;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final session = _authViewModel.session;
      final detailsFuture = _mediaRepository.getMediaDetails(
        _media.id,
        forceRefresh: forceRefresh,
      );
      final followingFuture = session.isAuthenticated && _userRepository != null
          ? _userRepository
                .getFollowingOnMedia(
                  _media.id,
                  excludeUserId: session.userId,
                  excludeUsername: session.username,
                  forceRefresh: forceRefresh,
                )
                .catchError((_) => const <FollowingMediaEntry>[])
          : Future.value(const <FollowingMediaEntry>[]);

      // Details show as soon as they arrive, without waiting for friends.
      final details = await detailsFuture;
      if (requestId != _requestId) return;
      _media = details;
      _reviews = details.reviews;
      _hasDetails = true;
      if (favouriteEdits == _favouriteEdits) {
        _isFavourite = details.isFavourite ?? false;
      }
      _isLoading = false;
      notifyListeners();
      final following = await followingFuture;
      if (requestId != _requestId) return;
      _followingEntries = following;
    } catch (e) {
      if (requestId != _requestId) return;
      _error = e;
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// How many discussions the Community tab shows.
  static const int _threadsShown = 3;

  List<ForumThread> _threads = const [];
  List<ForumThread> get threads => _threads;

  bool _hasMoreThreads = false;
  bool get hasMoreThreads => _hasMoreThreads;

  bool _isLoadingThreads = false;
  bool get isLoadingThreads => _isLoadingThreads;

  Object? _threadsError;
  Object? get threadsError => _threadsError;

  bool _askedForThreads = false;

  /// Loads the discussions the first time the Community tab opens, so a
  /// title's page asks for them only when they are looked at.
  Future<void> openCommunity() async {
    if (!_askedForThreads) await loadThreads();
  }

  Future<void> loadThreads({bool forceRefresh = false}) async {
    final repository = _forumRepository;
    if (repository == null || !repository.isAvailable || _isLoadingThreads) {
      return;
    }
    _askedForThreads = true;
    _isLoadingThreads = true;
    _threadsError = null;
    notifyListeners();
    try {
      final page = await repository.getMediaThreads(
        _media.id,
        sort: ForumThreadSort.recent,
        perPage: _threadsShown,
        forceRefresh: forceRefresh,
      );
      _threads = page.items;
      _hasMoreThreads = page.hasNextPage;
    } catch (e) {
      _threadsError = e;
    }
    _isLoadingThreads = false;
    notifyListeners();
  }

  /// Everything on the page again, as pulling it down asks for.
  Future<void> refresh() => Future.wait([
    loadDetails(forceRefresh: true),
    if (_askedForThreads) loadThreads(forceRefresh: true),
  ]);

  /// The address to open for a streaming link, one the site's app takes when
  /// there is one.
  Future<String> openableUrl(String url) async =>
      await _streamingLinks?.openableUrl(url) ?? url;

  /// Adds the title to the viewer's favourites or takes it out, showing it at
  /// once. Returns the new state, or null when there was nothing to do; when
  /// AniList refuses, goes back and rethrows.
  Future<bool?> toggleFavourite() async {
    final before = _isFavourite;
    if (before == null ||
        _isSavingFavourite ||
        !_authViewModel.session.isAuthenticated) {
      return null;
    }
    _isSavingFavourite = true;
    _favouriteEdits++;
    _isFavourite = !before;
    notifyListeners();
    try {
      await _mediaRepository.setFavourite(_media, favourite: !before);
      return !before;
    } catch (_) {
      _isFavourite = before;
      rethrow;
    } finally {
      _favouriteEdits++;
      _isSavingFavourite = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_reviewChanges?.cancel());
    unawaited(_threadChanges?.cancel());
    super.dispose();
  }
}
