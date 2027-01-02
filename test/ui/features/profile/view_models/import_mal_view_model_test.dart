import 'dart:convert';
import 'dart:typed_data';

import 'package:anix/data/repositories/mal_import_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/mal_import_service.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../helpers/fake_auth.dart';

/// A profile with empty lists and the favourite anime 1 and 2.
class _FavouritesOnlyService extends MalImportService {
  @override
  Future<List<MalListEntry>> fetchPublicList(
    String username,
    MediaType type, {
    void Function(int fetched)? onPageFetched,
    bool Function()? isCancelled,
  }) async => const [];

  @override
  Future<List<MalFavoriteItem>> fetchPublicFavorites(String username) async =>
      const [
        MalFavoriteItem(
          category: MalFavoriteCategory.anime,
          malId: 1,
          name: 'Cowboy Bebop',
        ),
        MalFavoriteItem(
          category: MalFavoriteCategory.anime,
          malId: 2,
          name: 'Trigun',
        ),
      ];
}

void main() {
  /// [onToggle] is told the AniList ids of each request that flips
  /// favourites; what it answers with, or throws, comes back.
  Future<ImportMalViewModel> buildVm(
    http.Response Function(List<Object?> ids) onToggle,
  ) async {
    final auth = AuthViewModel(authRepository: SignedInAuthRepository());
    await auth.initialize();
    var isCut = false;
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final query = body['query'] as String;
      if (query.contains('ToggleFavourite')) {
        final ids = (body['variables'] as Map<String, dynamic>).values.toList();
        try {
          return onToggle(ids);
        } catch (_) {
          isCut = true;
          rethrow;
        }
      }
      if (isCut && query.contains('favourites')) {
        throw http.ClientException('no connection');
      }
      return http.Response(
        jsonEncode({
          'data': {
            'animePage': {
              'media': [
                {'id': 11, 'idMal': 1},
                {'id': 12, 'idMal': 2},
              ],
            },
          },
        }),
        200,
      );
    });
    final vm = ImportMalViewModel(
      importRepository: MalImportRepository(
        graphqlService: AniListGraphqlService(client: client),
        malService: _FavouritesOnlyService(),
        batchDelay: Duration.zero,
      ),
      authViewModel: auth,
    );
    addTearDown(vm.dispose);
    return vm;
  }

  test('favourites whose answer got lost are not sent again', () async {
    final toggled = <List<Object?>>[];
    final vm = await buildVm((ids) {
      toggled.add(ids);
      throw http.ClientException('connection lost');
    });
    await vm.loadMalProfile('haruo');
    expect(vm.selectedNewFavoritesCount, 2);

    await vm.startImport();
    expect(vm.summary!.error, isNotNull);
    expect(vm.summary!.importedFavorites, 0);
    expect(vm.didImportAnything, isTrue);

    vm.clearSummary();
    expect(vm.selectedNewFavoritesCount, 0);
    await vm.startImport();
    expect(toggled, [
      [11, 12],
    ]);
  });

  test('a favourite AniList refused can be tried again', () async {
    final vm = await buildVm(
      (ids) => ids.contains(12)
          ? http.Response('{"errors":[{"message":"Validation"}]}', 400)
          : http.Response('{"data":{}}', 200),
    );
    await vm.loadMalProfile('haruo');
    await vm.startImport();
    expect(vm.summary!.importedFavorites, 1);
    expect(vm.summary!.failedTitles, ['Trigun']);
    final [sent, refused] = vm.profilePreview!.favorites;
    expect(sent.alreadyFavorited, isTrue);
    expect(refused.alreadyFavorited, isFalse);
    expect(vm.selectedNewFavoritesCount, 1);
  });

  test(
    'an error of the server itself may hide one that went through',
    () async {
      final vm = await buildVm((_) => http.Response('Bad gateway', 502));
      await vm.loadMalProfile('haruo');
      await vm.startImport();
      expect(vm.summary!.failedTitles, ['Cowboy Bebop', 'Trigun']);
      expect(vm.selectedNewFavoritesCount, 0);
    },
  );

  test('the last file picked wins, whichever is read first', () async {
    Uint8List xml(int count) => utf8.encode(
      '<myanimelist>${[for (var i = 1; i <= count; i++) '<anime><series_animedb_id>$i</series_animedb_id></anime>'].join()}</myanimelist>',
    );
    final vm = await buildVm((_) => http.Response('{"data":{}}', 200));
    // Big enough to be read on another isolate.
    final slow = vm.loadXmlBytes(xml(2000), 'big.xml');
    await vm.loadXmlBytes(xml(1), 'small.xml');
    await slow;
    expect(vm.xmlFileName, 'small.xml');
    expect(vm.xmlPreview!.totalCount, 1);

    await vm.loadXmlBytes(xml(2000), 'big.xml');
    expect(vm.xmlPreview!.totalCount, 2000);

    await vm.loadXmlBytes(utf8.encode('<anime>' * 3000), 'broken.xml');
    expect(vm.xmlPreview, isNull);
    expect(
      vm.error,
      isA<MalImportException>().having(
        (e) => e.code,
        'code',
        MalImportErrorCode.invalidXml,
      ),
    );
  });
}
