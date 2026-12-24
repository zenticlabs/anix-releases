import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';

/// The comments of a discussion, page by page.
class ForumThreadViewModel extends PagedViewModel<ForumComment> {
  ForumThreadViewModel({
    required this._repository,
    required this._authViewModel,
    required this._thread,
    this._commentId,
  });

  final ForumRepository _repository;
  final AuthViewModel _authViewModel;

  ForumThread _thread;
  ForumThread get thread => _thread;

  /// Whether the thread itself is here: one opened from a link has only its
  /// id at first.
  bool get hasPost => _thread.title.isNotEmpty;

  Object? _postError;
  Object? get postError => _postError;

  int? _commentId;

  /// Whether only the conversation a link pointed to shows.
  bool get showsOneConversation => _commentId != null;

  Future<void> showAllComments() async {
    if (_commentId == null) return;
    _commentId = null;
    await startOver();
  }

  @override
  Future<void> load({bool forceRefresh = false}) => Future.wait([
    if (!hasPost) _loadPost(),
    super.load(forceRefresh: forceRefresh),
  ]);

  Future<void> _loadPost() async {
    _postError = null;
    try {
      _thread = await _repository.getThread(_thread.id);
    } catch (e) {
      _postError = e;
    }
    notifyListeners();
  }

  bool get isSignedIn => _authViewModel.session.isAuthenticated;

  /// Whether the viewer wrote what [author] did.
  bool isOwn(SocialUserSummary author) =>
      _authViewModel.session.isViewer(author);

  /// The posts whose like is on its way; 0 is the opening one.
  final Set<int> _saving = {};

  Future<void> toggleThreadLike() => _toggleLike(
    0,
    (isLiked: _thread.isLiked, count: _thread.likeCount),
    save: () => _repository.toggleThreadLike(_thread),
    show: (like) => _thread = _thread.withLike(like),
  );

  Future<void> toggleCommentLike(ForumComment comment) => _toggleLike(
    comment.id,
    (isLiked: comment.isLiked, count: comment.likeCount),
    save: () => _repository.toggleCommentLike(comment.id),
    show: (like) => updateItems(
      (items) => [for (final item in items) item.withLike(comment.id, like)],
    ),
  );

  /// Shows the like at once; when AniList refuses, goes back and rethrows.
  Future<void> _toggleLike(
    int id,
    ForumLike before, {
    required Future<ForumLike> Function() save,
    required void Function(ForumLike like) show,
  }) async {
    if (!isSignedIn || !_saving.add(id)) return;
    final saved = save();
    show(before.toggled);
    notifyListeners();
    try {
      show(await saved);
    } catch (_) {
      show(before);
      rethrow;
    } finally {
      _saving.remove(id);
      notifyListeners();
    }
  }

  @override
  Future<ForumCommentPage> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) async {
    if (_commentId case final id?) {
      final conversation = await _repository.getConversation(id);
      if (conversation != null) {
        return ForumCommentPage(
          items: [conversation],
          hasNextPage: false,
          currentPage: 1,
        );
      }
      _commentId = null;
    }
    return _repository.getComments(
      thread.id,
      page: page,
      forceRefresh: forceRefresh,
      optional: optional,
    );
  }

  @override
  int idOf(ForumComment item) => item.id;
}
