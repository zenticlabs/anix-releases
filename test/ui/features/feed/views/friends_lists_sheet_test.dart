import 'package:anix/domain/models/social_user.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/view_models/friends_view_model.dart';
import 'package:anix/ui/features/feed/views/friends_lists_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final opened = <String>[];
  var finds = 0;

  Future<FeedViewModel> pump(
    WidgetTester tester, {
    List<SocialUserSummary>? following,
    double textScale = 1,
  }) async {
    opened.clear();
    finds = 0;
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await auth.signInWithToken(token: 'tok');
    addTearDown(auth.dispose);
    final repo = _SearchableUsers(FakeMediaRepository());
    if (following != null) repo.following = following;
    final feed = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: auth,
    );
    addTearDown(feed.dispose);
    await feed.loadFeed();
    final vm = FriendsViewModel(
      userRepository: repo,
      authViewModel: auth,
      titleIds: () => const [],
      debounce: Duration.zero,
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: textScale,
        child: FriendsListsSheet(
          viewModel: vm,
          feedViewModel: feed,
          onOpen: (friend) => opened.add(friend.name),
          onFindPeople: () => finds++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return feed;
  }

  testWidgets('shows what each friend is on, the pinned first, once', (
    tester,
  ) async {
    final feed = await pump(tester, textScale: 1.6);
    expect(find.text("Friends' lists"), findsOneWidget);
    expect(find.text("What they're watching now"), findsOneWidget);
    expect(find.text('Frieren'), findsOneWidget);
    double topOf(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(topOf('Alice'), lessThan(topOf('Bob')));

    feed.togglePin(const SocialUserSummary(id: 11, name: 'Bob'));
    await tester.pumpAndSettle();
    expect(find.text('Bob'), findsOneWidget);
    expect(topOf('Bob'), lessThan(topOf('Alice')));
    await tester.tap(find.text('Bob'));
    expect(opened, ['Bob']);
    expect(tester.takeException(), isNull);
  });

  Future<void> search(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip('Search people...'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), name);
    await tester.pumpAndSettle();
  }

  testWidgets('finds a friend by name, and the rest of AniList if asked', (
    tester,
  ) async {
    await pump(tester, textScale: 1.6);
    await search(tester, 'ali');
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Bob'), findsNothing);
    expect(find.text('Alister'), findsNothing);

    await tester.tap(find.text('Search AniList for "ali"'));
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('On AniList'), findsOneWidget);
    expect(find.text('Search AniList for "ali"'), findsNothing);
    await tester.tap(find.text('Alister'));
    expect(opened, ['Alister']);
    expect(tester.takeException(), isNull);

    // Back leaves the search before the sheet, and it starts over.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Alister'), findsNothing);
  });

  testWidgets('says when no friend has the name typed', (tester) async {
    await pump(tester);
    await search(tester, 'zoe');
    expect(find.text("You don't follow anyone by that name."), findsOneWidget);
    await tester.tap(find.text('Search AniList for "zoe"'));
    await tester.pumpAndSettle();
    expect(find.text('No users found.'), findsOneWidget);
  });

  testWidgets('who follows nobody is led to people', (tester) async {
    await pump(tester, following: const []);
    expect(find.text("You don't follow anyone yet"), findsOneWidget);
    await tester.tap(find.text('Find users'));
    expect(finds, 1);
  });
}

class _SearchableUsers extends FakeUserRepository {
  _SearchableUsers(super.mediaRepository);

  @override
  Future<List<SocialUserSummary>> searchUsers(String query) async => [
    for (final user in const [
      SocialUserSummary(id: 10, name: 'Alice', isFollowing: true),
      SocialUserSummary(id: 77, name: 'Alister', animeCount: 12),
    ])
      if (user.name.toLowerCase().contains(query)) user,
  ];
}
