import 'package:anix/app.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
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
import '../../../../helpers/sample_entries.dart';

void main() {
  testWidgets('changing tabs does not rebuild the four pages', (tester) async {
    SharedPreferences.setMockInitialValues({
      'anilist_username': 'animefan',
      'anilist_user_id': 1,
      'anix_appearance_setup_completed': true,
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

    // The same widget is not built again; a new one is, with all it holds.
    List<Widget> pages() => [
      for (final type in [MyListView, DiscoverView, FeedView, ProfileView])
        tester.widget(find.byType(type, skipOffstage: false)),
    ];
    final before = pages();
    await tester.tap(find.byType(NavigationDestination).at(1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final after = pages();
    for (var i = 0; i < 4; i++) {
      expect(identical(after[i], before[i]), isTrue, reason: '$i');
    }
  });
}
