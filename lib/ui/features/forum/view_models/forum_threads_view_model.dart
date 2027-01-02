import 'dart:async';

import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// Every discussion of a title, page by page; without one, those of every
/// episode and chapter.
class ForumThreadsViewModel extends PagedViewModel<ForumThread> {
  ForumThreadsViewModel({required this._repository, this._mediaId}) {
    _changes = _repository.changes.listen(
      (thread) => updateItems(thread.updatedIn),
    );
    _follows = _repository.follows.listen(
      (follow) => updateItems(follow.updatedIn),
    );
  }

  final ForumRepository _repository;
  final int? _mediaId;
  late final StreamSubscription<ForumThread> _changes;
  late final StreamSubscription<ForumFollow> _follows;

  ForumThreadSort _sort = ForumThreadSort.recent;
  ForumThreadSort get sort => _sort;

  Future<void> setSort(ForumThreadSort sort) async {
    if (sort == _sort) return;
    _sort = sort;
    await startOver();
  }

  @override
  Future<ForumThreadPage> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => switch (_mediaId) {
    final mediaId? => _repository.getMediaThreads(
      mediaId,
      sort: _sort,
      page: page,
      forceRefresh: forceRefresh,
      optional: optional,
    ),
    null => _repository.getThreads(
      sort: _sort,
      category: ForumCategory.releases,
      page: page,
      forceRefresh: forceRefresh,
      optional: optional,
    ),
  };

  @override
  int idOf(ForumThread item) => item.id;

  @override
  void dispose() {
    unawaited(_changes.cancel());
    unawaited(_follows.cancel());
    super.dispose();
  }
}
