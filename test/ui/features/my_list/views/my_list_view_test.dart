import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/media_type_selector.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  testWidgets(
    'MyListView keeps title, moves filter/view to header row 1 and type toggle beside search at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        'anilist_username': 'haruo',
        'anilist_user_id': 1,
      });

      final gql = AniListGraphqlService();
      addTearDown(gql.close);
      final mediaRepo = StaticListMediaRepository(gql, [sampleEntry()]);
      final userRepo = StubProfileUserRepository(gql, mediaRepo);
      final authVm = AuthViewModel(
        authRepository: AuthRepository(
          graphqlService: gql,
          storageService: AuthStorageService(
            secureStorage: MemorySecureStorage('fake_token'),
          ),
        ),
        enableDeepLinks: false,
      );
      addTearDown(authVm.dispose);
      await authVm.initialize();

      final listVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      addTearDown(listVm.dispose);
      final profileVm = ProfileViewModel(
        userRepository: userRepo,
        authViewModel: authVm,
      );
      addTearDown(profileVm.dispose);
      await listVm.loadLists();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.6),
            ),
            child: MyListView(viewModel: listVm, authViewModel: authVm),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('My List'), findsOneWidget);
      expect(find.text('Search anime...'), findsOneWidget);
      expect(find.byType(MediaTypeSelector), findsOneWidget);
      expect(find.byTooltip('Sort and filter'), findsOneWidget);
      // Old 3rd-row sort dropdown and text labels in compact selector should be gone.
      expect(find.text('Automatic'), findsNothing);
      expect(find.text('Anime'), findsNothing);
      expect(find.text('Manga'), findsNothing);

      // The pills switch lists. Rewatching has no titles.
      expect(find.text('Rewatching'), findsNothing);
      await tester.ensureVisible(find.text('Paused'));
      await tester.tap(find.text('Paused'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(listVm.selectedStatus, MediaListStatus.paused);
      expect(find.text('Paused'), findsOneWidget);
    },
  );

  testWidgets('their own lists are pills too', (tester) async {
    final vm = await tester.runAsync(myListWithThreeEntries);
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(authVm.dispose);
    await authVm.signInWithToken(token: 'tok');
    await tester.pumpWidget(
      MaterialApp(
        home: MyListView(viewModel: vm!, authViewModel: authVm),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Rewatching'), findsOneWidget);
    await tester.ensureVisible(find.text('Classics'));
    await tester.tap(find.text('Classics'));
    await tester.pumpAndSettle();
    expect(vm.customList, 'Classics');
    expect(tester.takeException(), isNull);
  });

  group('finishing a title', () {
    late _SavingRepository repo;
    late MyListViewModel listVm;

    Future<void> pumpList(
      WidgetTester tester,
      List<MediaListEntry> entries,
    ) async {
      SharedPreferences.setMockInitialValues({
        'anilist_username': 'haruo',
        'anilist_user_id': 1,
      });
      final gql = AniListGraphqlService();
      addTearDown(gql.close);
      repo = _SavingRepository(gql, entries);
      final authVm = AuthViewModel(
        authRepository: AuthRepository(
          graphqlService: gql,
          storageService: AuthStorageService(
            secureStorage: MemorySecureStorage('fake_token'),
          ),
        ),
        enableDeepLinks: false,
      );
      addTearDown(authVm.dispose);
      await authVm.initialize();
      listVm = MyListViewModel(mediaRepository: repo, authViewModel: authVm);
      addTearDown(listVm.dispose);
      final profileVm = ProfileViewModel(
        userRepository: StubProfileUserRepository(gql, repo),
        authViewModel: authVm,
      );
      addTearDown(profileVm.dispose);
      await listVm.loadLists();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: MyListView(viewModel: listVm, authViewModel: authVm),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapPlus(WidgetTester tester) async {
      await tester.tap(find.byIcon(AppIcons.add).first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    final finished = find.textContaining('moved to Completed.');

    testWidgets('says where the only title went', (tester) async {
      await pumpList(tester, [sampleEntry(progress: 11, score: 0)]);
      await tapPlus(tester);
      expect(finished, findsNothing);
      await tapPlus(tester);
      expect(tester.takeException(), isNull);
      expect(finished, findsOneWidget);
      expect(listVm.allEntries.single.status, MediaListStatus.completed);

      expect(listVm.filteredEntries, isEmpty);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a milestone still brings Suri in the notice', (tester) async {
      await pumpList(tester, [
        sampleEntry(progress: 12, score: 0),
        for (var id = 1; id < 10; id++)
          sampleEntry(id: id, status: MediaListStatus.completed, progress: 13),
      ]);
      await tapPlus(tester);
      expect(find.text('10 anime completed!'), findsOneWidget);
      // The notice's, and the one of the list now empty.
      expect(find.byType(SuriIllustration), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('can be undone', (tester) async {
      await pumpList(tester, [sampleEntry(progress: 12, score: 0)]);
      await tapPlus(tester);
      await tester.tap(find.text('Undo').last);
      await tester.pumpAndSettle();
      expect(listVm.allEntries.single.progress, 12);
      expect(listVm.allEntries.single.status, MediaListStatus.current);
    });

    testWidgets('a failed save brings the title back', (tester) async {
      await pumpList(tester, [sampleEntry(progress: 12, score: 0)]);
      repo.fails = true;
      await tapPlus(tester);
      expect(finished, findsNothing);
      expect(find.byType(InlineUndoPill), findsNothing);
      expect(listVm.allEntries.single.progress, 12);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}

/// Saves what it is given, or refuses it.
class _SavingRepository extends StaticListMediaRepository {
  _SavingRepository(super.gql, super.entries);

  bool fails = false;

  @override
  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    if (fails) throw const AniListException(AniListErrorCode.saveEntryFailed);
    return entries
        .firstWhere((e) => e.mediaId == mediaId)
        .copyWith(status: status, progress: progress);
  }
}
