import 'package:anix/app.dart';
import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/discover_view.dart';
import 'package:anix/ui/features/feed/views/feed_view.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/profile/views/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_notification_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/nav_bar.dart';
import '../../../../helpers/sample_entries.dart';

/// The real app, signed in, on a profile with nothing to show.
Future<void> pumpSignedInApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'anilist_username': 'animefan',
    'anilist_user_id': 1,
    'anix_appearance_setup_completed': true,
    'anix_list_layout_picked': true,
    'anix_seen_news': AppConfig.news,
  });
  final graphql = AniListGraphqlService();
  addTearDown(graphql.close);
  final media = StaticListMediaRepository(graphql, [sampleEntry(id: 1)]);
  await tester.pumpWidget(
    AniXApp(
      authRepositoryOverride: AuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(
          secureStorage: MemorySecureStorage('fake_token'),
        ),
      ),
      mediaRepositoryOverride: media,
      userRepositoryOverride: StubProfileUserRepository(graphql, media),
      notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
      forceAppearanceSetupOnLaunch: false,
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('changing tabs does not rebuild the four pages', (tester) async {
    await pumpSignedInApp(tester);

    // The same widget is not built again; a new one is, with all it holds.
    List<Widget> pages() => [
      for (final type in [MyListView, DiscoverView, FeedView, ProfileView])
        tester.widget(find.byType(type, skipOffstage: false)),
    ];
    final before = pages();
    await tester.tap(navTab(1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final after = pages();
    for (var i = 0; i < 4; i++) {
      expect(identical(after[i], before[i]), isTrue, reason: '$i');
    }
  });

  testWidgets('a tab asks for its data once nothing moves', (tester) async {
    await pumpSignedInApp(tester);
    DiscoverViewModel explore() => tester
        .widget<DiscoverView>(find.byType(DiscoverView, skipOffstage: false))
        .viewModel;
    await tester.tap(navTab(1));
    await tester.pump();
    await tester.pump(AppMotion.tabAtRest - const Duration(milliseconds: 20));
    // The page that opens already has its shape.
    expect(explore().isLoadingHome, isFalse);
    expect(explore().showcaseError, isNull);
    expect(find.byType(DiscoverShowcaseSkeleton), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 60));
    expect(explore().isLoadingHome || explore().showcaseError != null, isTrue);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a tap on the open List opens its search', (tester) async {
    await pumpSignedInApp(tester);
    expect(find.byType(TextField).hitTestable(), findsNothing);
    await tester.tap(navTab(0));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
  });

  testWidgets('a profile tab with nothing in it can be left', (tester) async {
    await pumpSignedInApp(tester);
    await tester.tap(navTab(3));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    for (final tab in ['Activity', 'Stats', 'Overview']) {
      await tester.tap(find.text(tab).hitTestable().first);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull, reason: tab);
    }
  });
}
