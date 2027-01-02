import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// The public threads of one type in AniX's forum.
class AniXThreadsViewModel extends PagedViewModel<AniXThread> {
  AniXThreadsViewModel({required this._repository, required this.type}) {
    _updates = _repository.updates.listen(_showVote);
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
    final isVoted = !thread.isVoted;
    _showVote(
      thread.withVote(
        isVoted: isVoted,
        votes: thread.votes + (isVoted ? 1 : -1),
      ),
    );
    try {
      // What the server counted comes by the repository's updates.
      await _repository.setVote(thread, isVoted: isVoted);
    } catch (_) {
      _showVote(thread);
      rethrow;
    } finally {
      _voting.remove(thread.id);
    }
  }

  /// Only the vote of [voted]: the rest of the one listed may be newer.
  void _showVote(AniXThread voted) => updateItems(
    (items) => [
      for (final item in items)
        item.id == voted.id
            ? item.withVote(isVoted: voted.isVoted, votes: voted.votes)
            : item,
    ],
  );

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
