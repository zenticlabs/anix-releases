import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';

/// A thread of AniX's forum, with its replies page by page.
class AniXThreadViewModel extends PagedViewModel<AniXPost> {
  AniXThreadViewModel({
    required this._repository,
    required this._authViewModel,
    required this._profileViewModel,
    required this.threadId,
    this._thread,
  });

  final AniXForumRepository _repository;
  final AuthViewModel _authViewModel;
  final ProfileViewModel _profileViewModel;
  final int threadId;

  AniXThread? _thread;

  /// What a list already showed of it, then all of it ([isWhole]).
  AniXThread? get thread => _thread;

  bool _isWhole = false;
  bool get isWhole => _isWhole;

  bool get isSignedIn => _authViewModel.session.isAuthenticated;

  bool _isTeam = false;

  /// Whether this phone answers as AniX.
  bool get isTeam => _isTeam;

  /// The replies but AniX's main answer, which has its own place.
  List<AniXPost> get replies {
    final answer = _thread?.answer?.id;
    return [
      for (final post in items)
        if (post.id != answer) post,
    ];
  }

  @override
  Future<AniListPage<AniXPost>> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) async {
    _isTeam = await _repository.isTeam();
    final (:thread, :posts) = await _repository.getThread(threadId, page: page);
    _thread = thread;
    _isWhole = true;
    // The next visit shows it as read; a failure only leaves the dot.
    if (thread.isMine && thread.isUnread && page == 1) {
      unawaited(_repository.markSeen(threadId).catchError((Object _) {}));
    }
    return posts;
  }

  @override
  int idOf(AniXPost item) => item.id;

  /// A private conversation opens at its end, so all of it comes.
  @override
  Future<void> load({bool forceRefresh = false}) async {
    await super.load(forceRefresh: forceRefresh);
    await loadMoreWhile(() => _thread?.isPrivate ?? false);
  }

  /// Loads it again up to the page on screen, for what was just sent to show.
  Future<void> _reload() async {
    final shown = items.length;
    await load();
    await loadMoreWhile(() => items.length <= shown);
  }

  bool _isVoting = false;

  Future<void> toggleVote() async {
    final before = _thread;
    if (before == null || !isSignedIn || _isVoting) return;
    _isVoting = true;
    // The whole thread may arrive meanwhile: only its vote changes.
    void show({required bool isVoted, required int votes}) {
      _thread = _thread?.withVote(isVoted: isVoted, votes: votes);
      notifyListeners();
    }

    final isVoted = !before.isVoted;
    show(isVoted: isVoted, votes: before.votes + (isVoted ? 1 : -1));
    try {
      final voted = await _repository.setVote(before, isVoted: isVoted);
      show(isVoted: voted.isVoted, votes: voted.votes);
    } catch (_) {
      show(isVoted: before.isVoted, votes: before.votes);
      rethrow;
    } finally {
      _isVoting = false;
    }
  }

  final Set<int> _liking = {};

  Future<void> toggleLike(AniXPost post) async {
    if (!isSignedIn || !_liking.add(post.id)) return;
    void show({required bool isLiked, required int count}) => updateItems(
      (items) => [
        for (final item in items)
          item.id == post.id
              ? item.withLike(isLiked: isLiked, count: count)
              : item,
      ],
    );
    final isLiked = !post.isLiked;
    show(isLiked: isLiked, count: post.likeCount + (isLiked ? 1 : -1));
    try {
      show(
        isLiked: isLiked,
        count: await _repository.setLike(post.id, isLiked: isLiked),
      );
    } catch (_) {
      show(isLiked: post.isLiked, count: post.likeCount);
      rethrow;
    } finally {
      _liking.remove(post.id);
    }
  }

  /// What was written and not sent, by the reply it answers; 0 is the thread.
  final Map<int, String> _drafts = {};
  String draftFor(int? postId) => _drafts[postId ?? 0] ?? '';
  void keepDraft(int? postId, String text) => _drafts[postId ?? 0] = text;

  /// As AniX, an answer to the thread itself goes on the blue card, and moves
  /// it on to [progress].
  Future<void> reply(String text, {int? to, AniXProgress? progress}) async {
    if (_isTeam) {
      await _repository.answer(
        threadId,
        text,
        parentId: to,
        progress: progress,
        isMain: to == null,
      );
    } else {
      await _repository.reply(
        threadId,
        text,
        parentId: to,
        avatarUrl: _profileViewModel.profile?.avatarUrl,
      );
    }
    _drafts.remove(to ?? 0);
    await _reload();
  }

  Future<void> deletePost(AniXPost post) async {
    await _repository.deletePost(post.id);
    updateItems((items) => [...items.where((item) => item.id != post.id)]);
  }

  Future<void> setProgress(AniXProgress progress) async {
    await _repository.setProgress(threadId, progress);
    await _reload();
  }

  Future<void> setLocked({required bool isLocked}) async {
    await _repository.setLocked(threadId, isLocked: isLocked);
    await _reload();
  }

  /// Deletes the thread, or one of its replies, and bans who wrote it; what
  /// undoes the ban ([unban]).
  Future<int> ban({AniXPost? post}) async {
    final person = await _repository.banAuthor(threadId, postId: post?.id);
    if (post != null) await _reload();
    return person;
  }

  Future<void> unban(int person) => _repository.unban(person);

  Future<void> deleteThread() => _repository.deleteThread(threadId);

  /// About the thread, or one of its replies.
  Future<void> report(AniXReportReason reason, {AniXPost? post}) =>
      _repository.report(threadId, reason, postId: post?.id);

  Future<void> blockAuthor({AniXPost? post}) async {
    await _repository.blockAuthor(threadId, postId: post?.id);
    if (post != null) await _reload();
  }
}
