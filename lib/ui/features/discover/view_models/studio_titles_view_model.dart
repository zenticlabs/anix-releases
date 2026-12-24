import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/utils/paged_view_model.dart';

enum StudioSort {
  popularity('POPULARITY_DESC'),
  score('SCORE_DESC'),
  newest('START_DATE_DESC');

  const StudioSort(this.apiValue);

  final String apiValue;
}

/// What a studio or producer worked on, page by page.
class StudioTitlesViewModel extends PagedViewModel<Media> {
  StudioTitlesViewModel({required this._repository, required this.studio});

  final CreditRepository _repository;
  final MediaStudio studio;

  StudioSort _sort = StudioSort.popularity;
  StudioSort get sort => _sort;

  Future<void> setSort(StudioSort sort) async {
    if (sort == _sort) return;
    _sort = sort;
    await startOver();
  }

  @override
  Future<AniListPage<Media>> fetchPage(
    int page, {
    required bool forceRefresh,
    required bool optional,
  }) => _repository.getStudioTitles(
    studio.id,
    sort: _sort.apiValue,
    page: page,
    forceRefresh: forceRefresh,
    optional: optional,
  );

  @override
  int idOf(Media item) => item.id;
}
