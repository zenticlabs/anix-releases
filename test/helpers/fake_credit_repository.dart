import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/media.dart';

/// Answers from memory, two pages of one item each.
class FakeCreditRepository extends CreditRepository {
  FakeCreditRepository() : super(graphqlService: AniListGraphqlService());

  final List<(String, int)> asked = [];

  AniListPage<T> _page<T extends Object>(T item, int page) =>
      AniListPage(items: [item], hasNextPage: page < 2, currentPage: page);

  @override
  Future<AniListPage<MediaCharacter>> getMediaCharacters(
    int mediaId, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async => _page(
    MediaCharacter(
      id: page,
      name: 'Character $page',
      role: 'MAIN',
      voices: [
        MediaVoice(id: 10 + page, name: 'Seiyuu $page', language: 'Japanese'),
        MediaVoice(id: 20 + page, name: 'Actor $page', language: 'English'),
      ],
    ),
    page,
  );

  @override
  Future<AniListPage<MediaStaffMember>> getMediaStaff(
    int mediaId, {
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async => _page(
    // The same person, with another job on each page.
    MediaStaffMember(id: 1, name: 'Keiichirou Saitou', role: 'Job $page'),
    page,
  );

  @override
  Future<AniListPage<Media>> getStudioTitles(
    int studioId, {
    required String sort,
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    asked.add((sort, page));
    return _page(
      Media(
        id: page,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: '$sort $page'),
      ),
      page,
    );
  }
}
