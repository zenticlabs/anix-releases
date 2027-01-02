import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/discover_view.dart';
import 'package:anix/ui/features/discover/views/widgets/explore_page.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/feed_view.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/views/appearance_settings_view.dart';
import 'package:anix/ui/features/profile/views/profile_view.dart';
import 'package:anix/ui/features/profile/views/settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_auth.dart';
import '../helpers/fake_media_repository.dart';
import '../helpers/fake_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'MediaDetailView, DiscoverView, FeedView, ProfileView Favourites, and SettingsView render cleanly under 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final mediaRepo = RaceFakeMediaRepository();
      final userRepo = RaceFakeUserRepository(mediaRepo);
      final graphql = AniListGraphqlService();
      final authRepo = CountingAuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(),
      );
      final authVm = AuthViewModel(
        authRepository: authRepo,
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
      final discoverVm = DiscoverViewModel(
        mediaRepository: mediaRepo,
        searchHistoryRepository: SearchHistoryRepository(
          storage: AuthStorageService(),
        ),
      );
      final feedVm = FeedViewModel(
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      await Future.wait([
        discoverVm.loadShowcase(),
        feedVm.loadFeed(),
        profileVm.loadProfile(),
      ]);

      Widget wrapScaled(Widget child) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: MaterialApp(theme: AppTheme.dark, home: child),
      );

      final listVm = MyListViewModel(
        mediaRepository: FakeMediaRepository(),
        authViewModel: authVm,
      );
      addTearDown(listVm.dispose);
      // 1. SettingsView + AppearanceSettingsView + toggle useDynamicCoverTheme
      final initialDynamic = authVm.session.useDynamicCoverTheme;
      await tester.pumpWidget(wrapScaled(SettingsView(authViewModel: authVm)));
      await tester.pump();
      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        wrapScaled(
          AppearanceSettingsView(
            authViewModel: authVm,
            myListViewModel: listVm,
          ),
        ),
      );
      await tester.pump();
      // The switches are below the choices.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pump();
      await tester.ensureVisible(find.byType(AppSwitch).first);
      await tester.pump();
      await tester.tap(find.byType(AppSwitch).first);
      await tester.pump();
      expect(authVm.session.useDynamicCoverTheme, !initialDynamic);
      expect(tester.takeException(), isNull);

      // 2. DiscoverView
      await tester.pumpWidget(
        wrapScaled(
          DiscoverView(
            viewModel: discoverVm,
            myListViewModel: myListVm,
            profileViewModel: profileVm,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ExplorePage), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 3. FeedView
      await tester.pumpWidget(
        wrapScaled(
          FeedView(
            viewModel: feedVm,
            authViewModel: authVm,
            profileViewModel: profileVm,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Activities'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final friend = find.byKey(const ValueKey('friend_pill_2'));
      await tester.ensureVisible(friend);
      await tester.pump();
      await tester.tap(friend);
      await tester.pumpAndSettle();
      expect(find.text('Profile'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 4. MediaDetailView
      await tester.pumpWidget(
        wrapScaled(
          MediaDetailView(
            viewModel: MediaDetailViewModel(
              mediaRepository: mediaRepo,
              userRepository: userRepo,
              authViewModel: authVm,
              initialMedia: const Media(
                id: 50,
                type: MediaType.anime,
                title: MediaTitle(userPreferred: 'Frieren'),
                episodes: 28,
              ),
            ),
            authViewModel: authVm,
            myListViewModel: myListVm,
            profileViewModel: profileVm,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Frieren'), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(tester.takeException(), isNull);

      // 5. ProfileView (switch to redesigned Stats tab under 1.6x TextScaler)
      await tester.pumpWidget(
        wrapScaled(
          ProfileView(
            viewModel: profileVm,
            authViewModel: authVm,
            myListViewModel: myListVm,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // The tab pills sit in one fixed row, Stats included.
      final statsTabFinder = find.text('Stats').first;
      await tester.ensureVisible(statsTabFinder);
      await tester.pump();
      await tester.tap(statsTabFinder);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      feedVm.dispose();
      discoverVm.dispose();
      profileVm.dispose();
      myListVm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );
}
