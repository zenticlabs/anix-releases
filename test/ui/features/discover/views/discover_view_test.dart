import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/manga_accent_scope.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/discover_view.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/sample_entries.dart';

/// Notes the titles whose recommendations it is asked for.
class _LikingRepository extends FakeMediaRepository {
  final anchors = <int>[];

  @override
  Future<List<Media>> recommendationsFor(
    int mediaId, {
    int perPage = 25,
  }) async {
    anchors.add(mediaId);
    return const [];
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Explore as the home shows it, in manga's colors when it searches manga.
  Future<({DiscoverViewModel vm, MyListViewModel list})> pump(
    WidgetTester tester,
    FakeMediaRepository repo, {
    void Function(DiscoverViewModel vm)? before,
  }) async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    await auth.signInWithToken(token: 'tok');
    final vm = DiscoverViewModel(
      mediaRepository: repo,
      searchHistoryRepository: SearchHistoryRepository(
        storage: AuthStorageService(),
      ),
    );
    addTearDown(vm.dispose);
    final list = MyListViewModel(mediaRepository: repo, authViewModel: auth);
    addTearDown(list.dispose);
    final profile = ProfileViewModel(
      userRepository: FakeUserRepository(repo),
      authViewModel: auth,
    );
    addTearDown(profile.dispose);
    before?.call(vm);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: ListenableBuilder(
          listenable: vm,
          builder: (context, child) => MangaAccentScope(
            isManga: vm.filter.type == MediaType.manga,
            child: child!,
          ),
          child: DiscoverView(
            viewModel: vm,
            myListViewModel: list,
            profileViewModel: profile,
          ),
        ),
      ),
    );
    return (vm: vm, list: list);
  }

  for (final wasOpen in [false, true]) {
    testWidgets(
      'a search from My List opens on it, Explore seen before: $wasOpen',
      (tester) async {
        final repo = FakeMediaRepository();
        void ask(DiscoverViewModel vm) =>
            vm.askSearch('berserk', MediaType.manga);
        final (:vm, list: _) = await pump(
          tester,
          repo,
          before: wasOpen ? null : ask,
        );
        if (wasOpen) ask(vm);
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextField, 'berserk'), findsOneWidget);
        expect(vm.filter.search, 'berserk');
        expect(vm.filter.type, MediaType.manga);
        expect(repo.discoverCalls, 1);
        expect(vm.takeAskedSearch(), isNull);
        expect(tester.takeException(), isNull);

        // Back to anime, what was typed is still there.
        await vm.updateFilter(vm.filter.copyWith(type: MediaType.anime));
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextField, 'berserk'), findsOneWidget);
      },
    );
  }

  testWidgets('pulling the results down asks AniList again', (tester) async {
    final repo = FakeMediaRepository();
    final (:vm, list: _) = await pump(tester, repo);
    vm.askSearch('berserk', MediaType.manga);
    await tester.pumpAndSettle();
    expect(repo.forcedDiscoverCalls, 0);

    await tester.fling(find.text('Title 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(repo.forcedDiscoverCalls, 1);
  });

  for (final isHeld in [false, true]) {
    testWidgets(
      'one tap on Close drops what was typed, held for a while: $isHeld',
      (tester) async {
        final repo = FakeMediaRepository();
        final (:vm, list: _) = await pump(tester, repo);
        await vm.loadShowcase();
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Search anime and manga...'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'bebop');
        await tester.pump(const Duration(seconds: 1));
        final asked = repo.discoverCalls;

        final finger = await tester.startGesture(
          tester.getCenter(find.byTooltip('Close')),
        );
        if (isHeld) await tester.pump(const Duration(milliseconds: 200));
        await finger.up();
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsNothing);
        expect(vm.filter.isSearch, isFalse);
        expect(repo.discoverCalls, asked);
      },
    );
  }

  testWidgets('the title liked today stays as others are scored', (
    tester,
  ) async {
    final repo = _LikingRepository()
      ..userListBuilder = (_, type) => [
        if (type == MediaType.anime)
          for (var id = 1; id <= 5; id++)
            sampleEntry(
              id: id,
              status: MediaListStatus.completed,
              score: id == 5 ? 9 : 0,
            ),
      ];
    final (vm: _, :list) = await pump(tester, repo);
    await list.loadLists(both: true);
    await tester.pump();
    final liked = list.entriesFor(MediaType.anime).last.mediaId;
    expect(repo.anchors, [liked]);

    // Each of them would change whose turn it is, whatever the day.
    repo.savedMedia = {
      for (final entry in list.entriesFor(MediaType.anime))
        entry.mediaId: entry.media,
    };
    for (var id = 501; id < 505; id++) {
      await list.changeScore(list.findEntry(id)!, 9);
    }
    await tester.pump();
    expect(repo.anchors, [liked]);

    // Off the list, another takes its place.
    await list.deleteEntry(list.findEntry(liked)!);
    await tester.pump();
    expect(repo.anchors, hasLength(2));
  });
}
