import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// One review being read: opens with what the list knew of it, then its text
/// arrives.
class ReviewViewModel extends ChangeNotifier with SafeChangeNotifier {
  ReviewViewModel({
    required this._repository,
    required this._authViewModel,
    required this._review,
    required this._mediaId,
  });

  final ReviewRepository _repository;
  final AuthViewModel _authViewModel;
  final int _mediaId;

  MediaReview _review;
  MediaReview get review => _review;

  bool _hasText = false;
  bool get hasText => _hasText;

  Object? _error;
  Object? get error => _error;

  int _requestId = 0;
  bool _isVoting = false;

  bool get isSignedIn => _authViewModel.session.isAuthenticated;

  /// Nobody votes on their own review.
  bool get isOwn =>
      isSignedIn && _authViewModel.session.userId == review.user.id;

  Future<void> load({bool forceRefresh = false}) async {
    final requestId = ++_requestId;
    _error = null;
    notifyListeners();
    try {
      final review = await _repository.getReview(
        _review.id,
        forceRefresh: forceRefresh,
      );
      if (requestId != _requestId) return;
      _review = review;
      _hasText = true;
    } catch (e) {
      if (requestId != _requestId) return;
      _error = e;
    }
    notifyListeners();
  }

  /// Votes, showing it at once; when AniList refuses, goes back and rethrows.
  Future<void> vote(ReviewVote vote) async {
    // The viewer's current vote comes with the text.
    if (_isVoting || !_hasText || !isSignedIn || isOwn) return;
    final before = _review;
    _isVoting = true;
    // An answer still on its way would bring the old vote back.
    _requestId++;
    _review = before.withVote(vote);
    notifyListeners();
    try {
      _review = await _repository.vote(before, vote, mediaId: _mediaId);
    } catch (_) {
      _review = before;
      rethrow;
    } finally {
      _isVoting = false;
      notifyListeners();
    }
  }
}
