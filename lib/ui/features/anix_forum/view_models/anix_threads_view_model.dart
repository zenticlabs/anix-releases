import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// The public threads of one type in AniX's forum.
class AniXThreadsViewModel extends PagedViewModel<AniXThread> {
  AniXThreadsViewModel({required this._repository, required this.type}) {
    _updates = _repository.updates.listen(
      (thread) => updateItems(
        (items) => [
          for (final item in items)
            item.id == thread.id
                ? item.withVote(isVoted: thread.isVoted, votes: thread.votes)
                : item,
        ],
      ),
    );
    _changes = _repository.changes.listen((change) {
      if (change == AniXForumChange.threads) unawaited(load());
    });
  }

  final AniXForumRepository _repository;
  final AniXThreadType type;
  late final StreamSubscription<AniXThread> _updates;
  late final StreamSubscription<AniXForumChange> _changes;

  final Set<int> _voting = {};

  /// Shows the vote at once; when the server refuses, goes back and rethrows.
  Future<void> toggleVote(AniXThread thread) async {
    if (!_voting.add(thread.id)) return;
    void show(AniXThread changed) => updateItems(
      (items) => [
        for (final item in items) item.id == changed.id ? changed : item,
      ],
    );
    final isVoted = !thread.isVoted;
    show(
      thread.withVote(
        isVoted: isVoted,
        votes: thread.votes + (isVoted ? 1 : -1),
      ),
    );
    try {
      show(await _repository.setVote(thread, isVoted: isVoted));
    } catch (_) {
      show(thread);
      rethrow;
    } finally {
      _voting.remove(thread.id);
    }
  }

  @override
  Future<AniXThreadPage> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => _repository.getThreads(type, page: page);

  @override
  int idOf(AniXThread item) => item.id;

  @override
  void dispose() {
    unawaited(_updates.cancel());
    unawaited(_changes.cancel());
    super.dispose();
  }
}
