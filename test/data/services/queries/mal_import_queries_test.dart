import 'package:anix/data/services/queries/mal_import_queries.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('favoritesMatch aliases ids and flips MAL person names', () {
    final request = MalImportQueries.favoritesMatch(
      animeIds: const [1, 2],
      mangaIds: const [],
      searchItems: const [
        MalFavoriteItem(
          category: MalFavoriteCategory.character,
          malId: 10,
          name: 'Lamperouge, Lelouch',
        ),
        MalFavoriteItem(
          category: MalFavoriteCategory.studio,
          malId: 11,
          name: ' Sunrise ',
        ),
      ],
    );

    expect(request.document, contains('animePage: Page'));
    expect(request.document, isNot(contains('mangaPage')));
    expect(request.document, contains('c0: Page'));
    expect(request.document, contains('st1: Page'));
    expect(request.variables, {
      'animeIds': [1, 2],
      'c0': 'Lelouch Lamperouge',
      'st1': 'Sunrise',
    });
  });

  test('saveListEntries sends only the fields each entry has', () {
    final request = MalImportQueries.saveListEntries([
      (
        entry: const MalListEntry(
          malId: 5,
          type: MediaType.anime,
          title: 'A',
          status: MediaListStatus.completed,
          progress: 12,
          score: 8,
        ),
        mediaId: 50,
      ),
      (
        entry: const MalListEntry(
          malId: 6,
          type: MediaType.manga,
          title: 'B',
          status: MediaListStatus.current,
          progress: 3,
          progressVolumes: 1,
          score: 0,
          notes: '  re-read  ',
        ),
        mediaId: 60,
      ),
    ], useFallbackDates: false);

    expect(request.document, startsWith('mutation ('));
    expect(request.document, contains('e0: SaveMediaListEntry('));
    expect(request.document, contains('e1: SaveMediaListEntry('));
    expect(request.variables['m0'], 50);
    expect(request.variables['sr0'], 80);
    expect(request.variables.containsKey('sr1'), isFalse);
    expect(request.variables['pv1'], 1);
    expect(request.variables['n1'], 're-read');
  });

  test('toggleFavourites picks the argument per category', () {
    final request = MalImportQueries.toggleFavourites(const [
      MalFavoriteItem(
        category: MalFavoriteCategory.staff,
        malId: 1,
        name: 'X',
        aniListId: 99,
      ),
    ]);

    expect(request.document, contains(r'f0: ToggleFavourite(staffId: $id0)'));
    expect(request.variables, {'id0': 99});
  });
}
