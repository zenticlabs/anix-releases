import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/social_view.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_anix_forum.dart';
import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_forum_repository.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_notification_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final signedIn in [true, false]) {
    testWidgets('the titles change between the Feed and the forum, '
        '${signedIn ? 'signed in' : 'as a guest'}', (tester) async {
      tester.view.physicalSize = const Size(360, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final media = RaceFakeMediaRepository();
      final users = RaceFakeUserRepository(media);
      final auth = AuthViewModel(
        authRepository: CountingAuthRepository(
          graphqlService: AniListGraphqlService(),
          storageService: AuthStorageService(),
        ),
        enableDeepLinks: false,
      );
      if (signedIn) await auth.initialize();
      final feed = FeedViewModel(
        userRepository: users,
        mediaRepository: media,
        authViewModel: auth,
      );
      await feed.loadFeed();
      final repository = FakeForumRepository()..threads = [listedThread(1)];
      final forum = ForumHomeViewModel(repository: repository);
      final profile = ProfileViewModel(
        userRepository: users,
        authViewModel: auth,
      );
      final notifications = NotificationsViewModel(
        notificationRepository: FakeNotificationRepository(),
        authViewModel: auth,
      );
      final world = await ForumWorld.create(signedIn: signedIn);
      world.server.answers['GET home'] = {
        'counts': {'suggestion': 2},
        'latest': [threadJson(1)],
        'mine': {'count': 1, 'unread': signedIn ? 1 : 0},
      };
      final scroll = ScrollController();
      for (final it in <ChangeNotifier>[
        auth,
        feed,
        forum,
        profile,
        notifications,
        scroll,
      ]) {
        addTearDown(it.dispose);
      }
      var changes = 0;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!,
          ),
          home: SocialView(
            viewModel: feed,
            forumViewModel: forum,
            aniXForumViewModel: world.viewModel,
            authViewModel: auth,
            profileViewModel: profile,
            notificationsViewModel: notifications,
            scrollController: scroll,
            onPageChanged: () {
              changes++;
              if (forum.isOpen) forum.refreshIfStale();
              if (forum.page == SocialPage.aniXForum) {
                world.viewModel.refreshIfStale();
              }
            },
          ),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      expect(repository.searched, isEmpty);
      expect(tester.getSize(find.text('Forum')).height, greaterThan(0));

      await tester.tap(find.text('Forum'));
      await settle();
      expect((forum.isOpen, changes), (true, 1));
      expect(find.text('Thread 1'), findsOneWidget);
      expect(find.byTooltip('Search the forum'), findsOneWidget);

      await tester.tap(find.text('AniX'));
      await settle();
      expect((forum.page, changes), (SocialPage.aniXForum, 2));
      // Explained the first time only.
      expect(find.text('This forum is about the app'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await settle();
      expect(find.text('Suggestions'), findsOneWidget);
      expect(find.text('Yours'), signedIn ? findsOneWidget : findsNothing);

      await tester.tap(find.text('Feed'));
      await settle();
      expect((forum.isOpen, changes), (false, 3));
      expect(
        find.bySemanticsLabel(RegExp('News from AniX')),
        signedIn ? findsWidgets : findsNothing,
      );

      // The title goes back to the forum seen last.
      await tester.tap(find.text('Forum'));
      await settle();
      expect(forum.page, SocialPage.aniXForum);
      expect(find.text('This forum is about the app'), findsNothing);
      await tester.tap(find.text('Feed'));
      await settle();
      expect(find.text('Thread 1'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
