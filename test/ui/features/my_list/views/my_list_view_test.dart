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
      expect(find.byTooltip('Filters'), findsOneWidget);
      // Old 3rd-row sort dropdown and text labels in compact selector should be gone.
      expect(find.text('Automatic'), findsNothing);
      expect(find.text('Anime'), findsNothing);
      expect(find.text('Manga'), findsNothing);

      // The status button opens the pockets; picking one switches the list.
      await tester.tap(find.text('Watching'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.textContaining('Paused'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(listVm.selectedStatus, MediaListStatus.paused);
      expect(find.text('Paused'), findsOneWidget);
    },
  );

  group('finishing the highlight', () {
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

    final finished = find.text('COMPLETED');

    testWidgets('keeps the only title for a moment, then it leaves', (
      tester,
    ) async {
      await pumpList(tester, [sampleEntry(progress: 11, score: 0)]);
      await tapPlus(tester);
      expect(finished, findsNothing);
      await tapPlus(tester);
      expect(tester.takeException(), isNull);
      expect(finished, findsOneWidget);
      expect(listVm.allEntries.single.status, MediaListStatus.completed);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(finished, findsNothing);
      expect(listVm.highlight, isNull);
    });

    testWidgets('a milestone still brings Suri in the notice', (tester) async {
      await pumpList(tester, [
        sampleEntry(progress: 12, score: 0),
        for (var id = 1; id < 10; id++)
          sampleEntry(id: id, status: MediaListStatus.completed, progress: 13),
      ]);
      await tapPlus(tester);
      expect(finished, findsOneWidget);
      expect(find.text('10 anime completed!'), findsOneWidget);
      expect(find.byType(SuriIllustration), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('can be undone', (tester) async {
      await pumpList(tester, [sampleEntry(progress: 12, score: 0)]);
      await tapPlus(tester);
      await tester.tap(find.byType(InlineUndoPill));
      await tester.pumpAndSettle();
      expect(finished, findsNothing);
      expect(listVm.highlight?.progress, 12);
      expect(listVm.highlight?.status, MediaListStatus.current);
    });

    testWidgets('a title under it says where it went and can come back', (
      tester,
    ) async {
      await pumpList(tester, [
        sampleEntry(),
        sampleEntry(id: 102, progress: 12, score: 0),
      ]);
      final other = listVm.allEntries.firstWhere(
        (e) => e.mediaId != listVm.highlight!.mediaId,
      );
      await listVm.saveEntry(
        entryId: other.id,
        mediaId: other.mediaId,
        status: other.status,
        progress: 12,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.add).last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('moved to Completed.'), findsOneWidget);
      expect(find.byType(SuriIllustration), findsOneWidget);

      await tester.tap(find.text('Undo').last);
      await tester.pumpAndSettle();
      final back = listVm.allEntries.firstWhere((e) => e.id == other.id);
      expect(back.status, MediaListStatus.current);
      expect(back.progress, 12);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('a failed save brings the title back', (tester) async {
      await pumpList(tester, [sampleEntry(progress: 12, score: 0)]);
      repo.fails = true;
      await tapPlus(tester);
      expect(finished, findsNothing);
      expect(find.byType(InlineUndoPill), findsNothing);
      expect(listVm.highlight?.progress, 12);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('another list does not show it', (tester) async {
      await pumpList(tester, [sampleEntry(progress: 12, score: 0)]);
      await tapPlus(tester);
      listVm.setSelectedStatus(MediaListStatus.paused);
      await tester.pump();
      expect(finished, findsNothing);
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
