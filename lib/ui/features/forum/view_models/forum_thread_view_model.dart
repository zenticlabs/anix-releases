import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/review_text.dart';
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

  /// Whether what a list shows of the thread is here: one opened from a link
  /// has only its id at first.
  bool get hasThread => _thread.title.isNotEmpty;

  /// Whether its text is here too.
  bool get hasPost => hasThread && _thread.hasBody;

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
    if (!hasPost) loadPost(),
    super.load(forceRefresh: forceRefresh),
  ]);

  Future<void> loadPost() async {
    _postError = null;
    notifyListeners();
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
    show: (like) => _changeComments(
      (comments) => [
        for (final item in comments) item.withLike(comment.id, like),
      ],
    ),
  );

  void _changeComments(
    List<ForumComment> Function(List<ForumComment> comments) change,
  ) {
    _posted = change(_posted);
    updateItems(change);
  }

  /// The viewer's new comments on the thread: they belong at its end, which
  /// may not have been loaded.
  List<ForumComment> _posted = const [];

  /// The comments loaded, then the viewer's new ones.
  List<ForumComment> get comments {
    if (_posted.isEmpty) return items;
    final loaded = {for (final item in items) item.id};
    return [
      ...items,
      for (final comment in _posted)
        if (!loaded.contains(comment.id)) comment,
    ];
  }

  /// What was written and not sent, by the comment it answers; 0 is the
  /// thread.
  final Map<int, String> _drafts = {};
  String draftFor(ForumComment? to) => _drafts[to?.id ?? 0] ?? '';
  void keepDraft(ForumComment? to, String text) => _drafts[to?.id ?? 0] = text;

  bool _isSending = false;
  bool get isSending => _isSending;

  bool get isLocked => _thread.isLocked;

  /// Posts [text] on the thread, or as an answer to one of its comments.
  Future<void> postReply(String text, {ForumComment? to}) async {
    if (!isSignedIn || _isSending) return;
    _isSending = true;
    notifyListeners();
    try {
      final comment = await _repository.postComment(
        _thread,
        text,
        parentId: to?.id,
      );
      _drafts.remove(to?.id ?? 0);
      _thread = _thread.withReplyCount(_thread.replyCount + 1);
      if (to == null) {
        _posted = [..._posted, comment];
      } else {
        await _reloadConversation(to.id);
      }
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  /// Only AniList knows where an answer goes. The answer was posted already:
  /// it shows later when this fails.
  Future<void> _reloadConversation(int commentId) async {
    try {
      final fresh = await _repository.getConversation(commentId);
      if (fresh == null) return;
      _changeComments(
        (comments) => [
          for (final item in comments) item.id == fresh.id ? fresh : item,
        ],
      );
    } catch (_) {}
  }

  /// The comments on their way out.
  final Set<int> _deleting = {};
  bool isDeleting(ForumComment comment) => _deleting.contains(comment.id);

  Future<void> deleteComment(ForumComment comment) async {
    if (!isSignedIn || !_deleting.add(comment.id)) return;
    notifyListeners();
    try {
      await _repository.deleteComment(_thread, comment.id);
      _thread = _thread.withReplyCount(_thread.replyCount - 1);
      _changeComments(
        (comments) => [
          for (final item in comments)
            if (item.id != comment.id) item.without(comment.id),
        ],
      );
    } finally {
      _deleting.remove(comment.id);
      notifyListeners();
    }
  }

  /// [text] as AniList will show it.
  Future<List<ReviewBlock>> preview(String text) => _repository.preview(text);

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
