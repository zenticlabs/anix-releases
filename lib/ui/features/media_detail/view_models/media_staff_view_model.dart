import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

/// Everyone who made a title, page by page. Who had two jobs comes twice.
class MediaStaffViewModel extends PagedViewModel<MediaStaffMember> {
  MediaStaffViewModel({required this._repository, required this._mediaId});

  final CreditRepository _repository;
  final int _mediaId;

  @override
  Future<AniListPage<MediaStaffMember>> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => _repository.getMediaStaff(
    _mediaId,
    page: page,
    forceRefresh: forceRefresh,
    optional: optional,
  );

  @override
  int idOf(MediaStaffMember item) => Object.hash(item.id, item.role);
}
