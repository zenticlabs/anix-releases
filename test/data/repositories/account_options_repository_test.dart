import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers the account option reads and records every request.
class _RecordingGraphql extends AniListGraphqlService {
  final requests = <({String document, Map<String, dynamic> variables})>[];
  bool adult = false;

  @override
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
    String? accessToken,
    Duration? cacheTtl,
    bool forceRefresh = false,
    bool optional = false,
    bool publicData = false,
    Duration maxWait = AniListGraphqlService.maxRateLimitWait,
  }) async {
    requests.add((document: document, variables: variables));
    final viewer = {
      'id': 7,
      'options': {
        'titleLanguage': variables['titleLanguage'] ?? 'ROMAJI',
        'staffNameLanguage': 'ROMAJI_WESTERN',
        'displayAdultContent': variables['displayAdultContent'] ?? adult,
      },
      'mediaListOptions': {'scoreFormat': 'POINT_10_DECIMAL'},
    };
    return switch (document) {
      UserQueries.accountOptionsQuery => {'Viewer': viewer},
      UserQueries.updateAccountOptionsMutation => {'UpdateUser': viewer},
      _ => {
        'Page': {'media': <Object>[]},
      },
    };
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('loads the options and keeps the adult flag on the device', () async {
    final graphql = _RecordingGraphql()
      ..adult = true
      ..sessionToken = 'tok';
    final repo = AccountOptionsRepository(
      graphqlService: graphql,
      storage: AuthStorageService(),
    );
    final options = await repo.load();
    expect(options.displayAdultContent, isTrue);
    expect(repo.includeAdult, isTrue);

    final restored = AccountOptionsRepository(
      graphqlService: graphql,
      storage: AuthStorageService(),
    );
    await restored.restore();
    expect(restored.includeAdult, isTrue);
  });

  test('update sends only what changed', () async {
    final graphql = _RecordingGraphql();
    final repo = AccountOptionsRepository(
      graphqlService: graphql,
      storage: AuthStorageService(),
    );
    const current = AccountOptions();
    final saved = await repo.update(
      current,
      current.copyWith(titleLanguage: 'NATIVE'),
    );
    expect(saved.titleLanguage, 'NATIVE');
    expect(graphql.requests.single.variables, {'titleLanguage': 'NATIVE'});
    expect(await repo.update(current, current), current);
    expect(graphql.requests, hasLength(1));
  });

  test(
    'Explore leaves adult titles out unless the account shows them',
    () async {
      final graphql = _RecordingGraphql()..sessionToken = 'tok';
      final options = AccountOptionsRepository(
        graphqlService: graphql,
        storage: AuthStorageService(),
      );
      final media = MediaRepository(
        graphqlService: graphql,
        accountOptions: options,
      );
      await media.discoverMedia(perPage: 10);
      expect(graphql.requests.last.document, MediaQueries.discoverMediaQuery);
      expect(graphql.requests.last.variables['isAdult'], isFalse);

      graphql.adult = true;
      await options.load();
      await media.discoverMedia(perPage: 10);
      expect(graphql.requests.last.variables.containsKey('isAdult'), isFalse);
    },
  );

  test('a build without adult titles ignores the account', () async {
    final repo = AccountOptionsRepository(
      graphqlService: _RecordingGraphql()
        ..adult = true
        ..sessionToken = 'tok',
      storage: AuthStorageService(),
      allowsAdult: false,
    );
    await repo.load();
    expect(repo.includeAdult, isFalse);
    expect(repo.showsAdult, isFalse);
  });
}
