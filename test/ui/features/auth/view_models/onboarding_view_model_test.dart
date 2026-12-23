import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_media_repository.dart';

class _CoverMediaRepository extends FakeMediaRepository {
  @override
  Future<MediaPageResult> discoverMedia({
    int page = 1,
    int perPage = 20,
    MediaType type = MediaType.anime,
    String? search,
    List<String>? genres,
    List<String>? excludedGenres,
    TagFilter tags = TagFilter.none,
    List<String>? formats,
    String? status,
    MediaSeason? season,
    int? seasonYear,
    YearRange? years,
    List<String> sort = const ['TRENDING_DESC', 'POPULARITY_DESC'],
    bool forceRefresh = false,
    bool optional = false,
  }) async => const MediaPageResult(
    items: [
      Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'x'),
        coverLarge: 'https://img/1.jpg',
      ),
      Media(
        id: 2,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'x'),
        coverExtraLarge: 'https://img/2.jpg',
      ),
      Media(
        id: 3,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'x'),
        coverLarge: '',
      ),
    ],
    hasNextPage: false,
    currentPage: 1,
  );
}

void main() {
  test('keeps the non-empty trending covers', () async {
    final vm = OnboardingViewModel(mediaRepository: _CoverMediaRepository());
    addTearDown(vm.dispose);
    await vm.loadCovers();
    expect(vm.coverUrls, ['https://img/1.jpg', 'https://img/2.jpg']);
  });

  test('keeps the colored wall when covers fail to load', () async {
    final vm = OnboardingViewModel(
      mediaRepository: FakeMediaRepository()..failNextDiscover = true,
    );
    addTearDown(vm.dispose);
    await vm.loadCovers();
    expect(vm.coverUrls, isEmpty);
  });
}
