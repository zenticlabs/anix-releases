import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// Everything AniX announced, newest first.
class AniXAnnouncementsViewModel extends PagedViewModel<AniXAnnouncement> {
  AniXAnnouncementsViewModel({required this._repository}) {
    _changes = _repository.changes.listen((change) {
      if (change == AniXForumChange.threads) unawaited(load());
    });
  }

  final AniXForumRepository _repository;
  late final StreamSubscription<AniXForumChange> _changes;

  Future<void> delete(AniXAnnouncement announcement) =>
      _repository.deleteAnnouncement(announcement.id);

  @override
  Future<AniListPage<AniXAnnouncement>> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => _repository.getAnnouncements(page: page);

  @override
  int idOf(AniXAnnouncement item) => item.id;

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
