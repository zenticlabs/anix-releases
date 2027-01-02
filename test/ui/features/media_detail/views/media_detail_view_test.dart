import 'dart:async';

import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_app_bar.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_overview_skeleton.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_synopsis.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

class _PendingDetailsRepository extends RaceFakeMediaRepository {
  final details = Completer<Media>();

  @override
  Future<Media> getMediaDetails(int mediaId, {bool forceRefresh = false}) =>
      details.future;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the related content after a cover hero flight', (
    tester,
  ) async {
    // Tall enough that the lazily built list reaches the related content.
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final mediaRepo = RaceFakeMediaRepository();
    final userRepo = RaceFakeUserRepository(mediaRepo);
    final authVm = AuthViewModel(
      authRepository: CountingAuthRepository(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      ),
      enableDeepLinks: false,
    );
    await authVm.initialize();
    final myListVm = MyListViewModel(
      mediaRepository: mediaRepo,
      authViewModel: authVm,
    );
    final profileVm = ProfileViewModel(
      userRepository: userRepo,
      authViewModel: authVm,
    );

    const cover = Hero(tag: 'cover', child: SizedBox(width: 60, height: 90));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                cover,
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Stack(
                        children: [
                          MediaDetailView(
                            viewModel: MediaDetailViewModel(
                              mediaRepository: mediaRepo,
                              userRepository: userRepo,
                              authViewModel: authVm,
                              initialMedia: const Media(
                                id: 50,
                                type: MediaType.anime,
                                title: MediaTitle(userPreferred: 'Frieren'),
                              ),
                            ),
                            authViewModel: authVm,
                            myListViewModel: myListVm,
                            profileViewModel: profileVm,
                          ),
                          // A matching hero makes the route build offstage
                          // first, as a flying MediaCover does.
                          cover,
                        ],
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(MediaDetailRelatedContent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says there is no synopsis only once the details arrive', (
    tester,
  ) async {
    const media = Media(
      id: 50,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Frieren'),
    );
    final mediaRepo = _PendingDetailsRepository();
    final userRepo = RaceFakeUserRepository(mediaRepo);
    final authVm = AuthViewModel(
      authRepository: CountingAuthRepository(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      ),
      enableDeepLinks: false,
    );
    await authVm.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaDetailView(
          viewModel: MediaDetailViewModel(
            mediaRepository: mediaRepo,
            userRepository: userRepo,
            authViewModel: authVm,
            initialMedia: media,
          ),
          authViewModel: authVm,
          myListViewModel: MyListViewModel(
            mediaRepository: mediaRepo,
            authViewModel: authVm,
          ),
          profileViewModel: ProfileViewModel(
            userRepository: userRepo,
            authViewModel: authVm,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No synopsis available.'), findsNothing);
    // The places of what comes, and nothing that it would push away.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(MediaDetailOverviewSkeleton), findsOneWidget);
    expect(find.byType(MediaDetailSynopsis), findsNothing);
    final synopsis = tester.getTopLeft(find.text('Synopsis'));

    mediaRepo.details.complete(media);
    await tester.pumpAndSettle();
    expect(find.text('No synopsis available.'), findsOneWidget);
    expect(find.byType(MediaDetailOverviewSkeleton), findsNothing);
    expect(tester.getTopLeft(find.text('Synopsis')), synopsis);
  });

  group('signed in', () {
    const media = Media(
      id: 50,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Frieren'),
      status: 'RELEASING',
      episodes: 28,
    );

    /// The page of [media], its details still to come.
    Future<({MyListViewModel list, _PendingDetailsRepository repo})> pump(
      WidgetTester tester,
    ) async {
      final repo = _PendingDetailsRepository();
      final users = RaceFakeUserRepository(repo);
      final auth = AuthViewModel(
        authRepository: CountingAuthRepository(
          graphqlService: AniListGraphqlService(),
          storageService: AuthStorageService(),
        ),
        enableDeepLinks: false,
      );
      await auth.initialize();
      final list = MyListViewModel(mediaRepository: repo, authViewModel: auth);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: MediaDetailView(
            viewModel: MediaDetailViewModel(
              mediaRepository: repo,
              userRepository: users,
              authViewModel: auth,
              initialMedia: media,
            ),
            authViewModel: auth,
            myListViewModel: list,
            profileViewModel: ProfileViewModel(
              userRepository: users,
              authViewModel: auth,
            ),
          ),
        ),
      );
      await tester.pump();
      return (list: list, repo: repo);
    }

    testWidgets('a change in the list shows, without the rest of the page '
        'being made again', (tester) async {
      final (:list, repo: _) = await pump(tester);
      expect(find.text('Not on your list'), findsOneWidget);
      final header = tester.widget(find.byType(MediaDetailHeader));

      await list.saveEntry(
        mediaId: 50,
        status: MediaListStatus.paused,
        progress: 3,
      );
      await tester.pump();
      expect(find.text('Paused'), findsOneWidget);
      expect(tester.widget(find.byType(MediaDetailHeader)), same(header));
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the bar follows the header as it scrolls and grows', (
      tester,
    ) async {
      final (list: _, :repo) = await pump(tester);
      double solidity() => tester
          .widget<MediaDetailAppBar>(find.byType(MediaDetailAppBar))
          .solidity;
      expect(solidity(), 0);

      final gesture = await tester.startGesture(const Offset(400, 500));
      for (var i = 0; i < 100 && solidity() < 0.8; i++) {
        await gesture.moveBy(const Offset(0, -5));
        await tester.pump();
      }
      final before = solidity();
      expect(before, inInclusiveRange(0.8, 0.99));

      // Its details bring one more line, when the next episode airs.
      repo.details.complete(
        Media(
          id: 50,
          type: MediaType.anime,
          title: media.title,
          status: media.status,
          episodes: 28,
          nextAiringEpisode: AiringEpisode(
            episode: 4,
            airingAt:
                DateTime.now()
                    .add(const Duration(days: 3))
                    .millisecondsSinceEpoch ~/
                1000,
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining('Episode 4'), findsOneWidget);
      expect(solidity(), lessThan(before));
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    });
  });
}
