import 'dart:convert';

import 'package:anix/data/repositories/mal_import_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/mal_import_service.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/import_mal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../../helpers/fake_auth.dart';

class _FakeMalService extends MalImportService {
  _FakeMalService({this.animeCount = 1});

  final int animeCount;

  @override
  Future<List<MalListEntry>> fetchPublicList(
    String username,
    MediaType type, {
    void Function(int fetched)? onPageFetched,
    bool Function()? isCancelled,
  }) async => [
    for (var i = 0; i < (type == MediaType.anime ? animeCount : 1); i++)
      MalListEntry(
        malId: type == MediaType.anime ? 1 + i * 2 : 2,
        type: type,
        title: type == MediaType.anime ? 'Cowboy Bebop $i' : 'Berserk',
        status: MediaListStatus.completed,
        progress: 10,
        score: 8,
      ),
  ];

  @override
  Future<List<MalFavoriteItem>> fetchPublicFavorites(String username) async =>
      const [];
}

class _DoneViewModel extends ImportMalViewModel {
  _DoneViewModel({
    required super.importRepository,
    required super.authViewModel,
  });

  @override
  bool get didImportAnything => true;
}

void main() {
  Future<ImportMalViewModel> buildVm(
    int animeCount, {
    bool readsProfiles = true,
  }) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    return ImportMalViewModel(
      importRepository: MalImportRepository(
        graphqlService: AniListGraphqlService(
          client: MockClient((_) async => http.Response('{"data":{}}', 200)),
        ),
        malService: _FakeMalService(animeCount: animeCount),
      ),
      authViewModel: authVm,
      readsProfiles: readsProfiles,
    );
  }

  testWidgets('a small MAL list imports here, through the API', (tester) async {
    final importVm = await buildVm(1);
    addTearDown(importVm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: MediaQueryData.fromView(
            tester.view,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: Scaffold(body: ImportMalSheet(viewModel: importVm)),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'haruo');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    // The header turns into the loaded profile.
    expect(find.text('haruo'), findsOneWidget);
    expect(find.text('1 anime • 1 manga • 0 favorites'), findsOneWidget);
    expect(
      find.text('Small list: you can import it right here.'),
      findsOneWidget,
    );
    expect(find.text('Overwrite existing'), findsOneWidget);
    expect(find.text('Import 2 to @TestUser'), findsOneWidget);

    // Choosing the site path swaps the action and drops the API-only option.
    await tester.tap(find.text('On the AniList site'));
    await tester.pump();
    expect(find.text('Overwrite existing'), findsNothing);
    expect(find.text('Continue on the site'), findsOneWidget);

    // Changing the profile goes back to the search.
    await tester.tap(find.byTooltip('Change profile'));
    await tester.pump();
    expect(find.text('Search'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a big MAL list goes through the AniList site importer', (
    tester,
  ) async {
    final importVm = await buildVm(70);
    addTearDown(importVm.dispose);

    final saved = <String, String>{};
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: MediaQueryData.fromView(
            tester.view,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: Scaffold(
            body: ImportMalSheet(
              viewModel: importVm,
              saveXmlOverride: (name, bytes) async {
                saved[name] = utf8.decode(bytes);
                return true;
              },
              openUrlOverride: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'haruo');
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(
      find.text('Big list! Go through the site: it all goes in at once.'),
      findsOneWidget,
    );
    expect(
      find.text('Only for lists of up to 60 items. This one has 71.'),
      findsOneWidget,
    );
    // Nothing goes through the API: no overwrite switch, no import button.
    expect(find.text('Overwrite existing'), findsNothing);
    expect(find.textContaining(' to @'), findsNothing);
    // The disabled app option can't be picked.
    await tester.tap(find.text('In the app'));
    await tester.pump();
    expect(find.text('Overwrite existing'), findsNothing);

    await tester.tap(find.text('Continue on the site'));
    await tester.pumpAndSettle();
    expect(find.text('Now just upload the files on the site.'), findsOneWidget);
    expect(find.text('70 entries'), findsOneWidget);

    await tester.tap(find.text('Save').first);
    await tester.pump();
    await tester.tap(find.text('Save').first);
    await tester.pump();
    expect(saved.keys, ['animelist_haruo.xml', 'mangalist_haruo.xml']);
    expect(
      find.text('XML saved. Upload it on the AniList site.'),
      findsOneWidget,
    );
    expect(saved['animelist_haruo.xml'], contains('Cowboy Bebop 69'));
    expect(saved['mangalist_haruo.xml'], contains('<manga_mangadb_id>2<'));
    expect(find.text('Saved'), findsNWidgets(2));

    await tester.ensureVisible(find.text('Open AniList importer'));
    await tester.tap(find.text('Open AniList importer'));
    await tester.pump();
    expect(opened, [Uri.parse('https://anilist.co/settings/import')]);

    await tester.tap(find.text('Back'));
    await tester.pump();
    expect(find.text('Continue on the site'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'ImportMalSheet renders both tabs under 1.6x TextScaler and previews picked XML',
    (tester) async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final repo = MalImportRepository(
        graphqlService: AniListGraphqlService(
          client: MockClient((_) async => http.Response('{"data":{}}', 200)),
        ),
      );

      const sampleXml = '''<myanimelist>
      <myinfo><user_name>haruo</user_name></myinfo>
      <anime>
        <series_animedb_id>1</series_animedb_id>
        <series_title>Cowboy Bebop</series_title>
        <my_watched_episodes>26</my_watched_episodes>
        <my_score>10</my_score>
        <my_status>Completed</my_status>
      </anime>
    </myanimelist>''';

      final importVm = ImportMalViewModel(
        importRepository: repo,
        authViewModel: authVm,
      );
      addTearDown(importVm.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: MediaQuery(
            data: MediaQueryData.fromView(
              tester.view,
            ).copyWith(textScaler: const TextScaler.linear(1.6)),
            child: Scaffold(
              body: ImportMalSheet(
                viewModel: importVm,
                pickXmlOverride: () async => (
                  name: 'animelist.xml',
                  bytes: Uint8List.fromList(utf8.encode(sampleXml)),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Import from MyAnimeList'), findsOneWidget);
      expect(find.text('MAL profile'), findsOneWidget);
      expect(find.text('XML file'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('XML file'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Select .xml or .xml.gz'));
      await tester.pumpAndSettle();

      expect(find.text('animelist.xml'), findsOneWidget);
      expect(find.textContaining('Anime: 1'), findsOneWidget);
      expect(find.text('Import 1 to @TestUser'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a build that reads no MAL page offers only the file', (
    tester,
  ) async {
    final importVm = await buildVm(1, readsProfiles: false);
    addTearDown(importVm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ImportMalSheet(viewModel: importVm)),
      ),
    );
    expect(find.text('MAL profile'), findsNothing);
    expect(find.textContaining('Export your list'), findsOneWidget);
    importVm.setTab(0);
    expect(importVm.selectedTab, 1);
  });

  testWidgets('going back or tapping outside tells of an import', (
    tester,
  ) async {
    final importVm = _DoneViewModel(
      importRepository: MalImportRepository(
        graphqlService: AniListGraphqlService(),
      ),
      authViewModel: AuthViewModel(authRepository: FakeAuthRepository()),
    );
    addTearDown(importVm.dispose);
    final results = <bool?>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => results.add(
              await showModalBottomSheet<bool>(
                context: context,
                isScrollControlled: true,
                builder: (_) => ImportMalSheet(viewModel: importVm),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(results, [true]);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(results, [true, true]);
  });
}
