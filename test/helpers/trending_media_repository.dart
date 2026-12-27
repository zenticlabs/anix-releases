import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/trending_title.dart';
import 'package:anix/ui/core/utils/cover_top.dart';

import 'fake_media_repository.dart';

/// Every cover is a calm, dark one.
Future<CoverTop?> calmCoverTop(String url) async =>
    const CoverTop(detail: 0, light: 0);

/// Trending anime as the onboarding asks for them: 1 and 2 are airing (none if
/// [airs] is false, every one if [allAir]), 3 to 5 finished, 6 has no cover and
/// 7 isn't out. Only 1 has a name in English.
class TrendingMediaRepository extends FakeMediaRepository {
  TrendingMediaRepository({
    this.airs = true,
    this.extra = 0,
    this.faceless,
    this.allAir = false,
  });

  final bool airs;
  final bool allAir;

  /// How many more finished anime there are, from 11 on.
  final int extra;

  /// The title whose characters have no picture.
  final int? faceless;

  @override
  Future<List<TrendingTitle>> trendingTitles({required int perPage}) async => [
    for (final id in [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      for (var i = 0; i < extra; i++) 11 + i,
    ])
      TrendingTitle(
        faces: id == faceless
            ? const []
            : ['https://img/a$id.jpg', 'https://img/b$id.jpg'],
        media: Media(
          id: id,
          type: MediaType.anime,
          title: MediaTitle(
            userPreferred: 'Title $id',
            english: id == 1 ? 'English $id' : null,
          ),
          status: id == 7 ? 'NOT_YET_RELEASED' : 'FINISHED',
          episodes: 24,
          coverExtraLarge: id == 6 ? '' : 'https://img/$id.jpg',
          nextAiringEpisode: allAir || (airs && id < 3)
              ? const AiringEpisode(episode: 12, airingAt: 1800000000)
              : null,
        ),
      ),
  ];
}
