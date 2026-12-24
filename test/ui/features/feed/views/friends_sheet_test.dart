import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/models/suggested_person.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/view_models/friends_view_model.dart';
import 'package:anix/ui/features/feed/views/friends_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/pump.dart';

class _Repository extends FakeUserRepository {
  _Repository() : super(FakeMediaRepository()) {
    people = const [
      SuggestedPerson(
        user: SocialUserSummary(id: 50, name: 'Okabe'),
        shared: [
          Media(
            id: 1,
            type: MediaType.anime,
            title: MediaTitle(userPreferred: 'Steins;Gate'),
          ),
        ],
      ),
    ];
  }

  final follows = <int>[];

  @override
  Future<bool> toggleFollow(int userId) async {
    follows.add(userId);
    return super.toggleFollow(userId);
  }

  @override
  Future<List<SocialUserSummary>> searchUsers(String query) async => const [
    SocialUserSummary(id: 60, name: 'Alina', isFollowing: true),
    SocialUserSummary(id: 61, name: 'Alix', animeCount: 12),
  ];
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  late _Repository repo;
  late FeedViewModel feed;
  final opened = <String>[];

  Future<void> pump(
    WidgetTester tester, {
    bool discover = false,
    double textScale = 1,
  }) async {
    opened.clear();
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    repo = _Repository();
    feed = FeedViewModel(
      userRepository: repo,
      mediaRepository: FakeMediaRepository(),
      authViewModel: authVm,
    );
    addTearDown(feed.dispose);
    await feed.loadFeed();
    final vm = FriendsViewModel(
      userRepository: repo,
      authViewModel: authVm,
      titleIds: () => [1],
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: textScale,
        child: FriendsSheet(
          viewModel: vm,
          feedViewModel: feed,
          onOpenUser: opened.add,
          startsAtDiscover: discover,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens a friend; pins others in a mode of its own', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('2 friends'), findsOneWidget);
    expect(find.text('Watching Frieren'), findsOneWidget);
    await tester.tap(find.text('Alice'));
    expect(opened, ['Alice']);

    await tester.tap(find.byTooltip('Pin friends'));
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsNothing);
    await tester.tap(find.text('Bob'));
    await tester.pumpAndSettle();
    expect(opened, ['Alice'], reason: 'a tap picks instead of opening');
    expect(find.text('Pinned'), findsNothing, reason: 'nothing moves yet');
    expect(feed.pinnedFriends.single.name, 'Bob');

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Pinned'), findsOneWidget);
    expect(find.text('Bob'), findsNWidgets(2));
    expect(find.byIcon(AppIcons.pinned), findsOneWidget);
  });

  testWidgets('while pinning, the search only finds friends and Back ends it', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Pin friends'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ali');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Alix'), findsNothing);
    await tester.tap(find.text('Alina'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(feed.pinnedFriends.single.name, 'Alina');
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Pinned'), findsOneWidget);
  });

  testWidgets('finds friends first, then the rest of AniList', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'ali');
    await tester.pump();
    expect(find.text('Alice'), findsOneWidget, reason: 'loaded already');
    expect(find.text('Bob'), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    final names = ['Your friends', 'Alice', 'Alina', 'On AniList', 'Alix'];
    final tops = [for (final n in names) tester.getTopLeft(find.text(n)).dy];
    expect(tops, [...tops]..sort());
  });

  testWidgets('follows someone suggested; a failure undoes it', (tester) async {
    await pump(tester, discover: true);
    expect(find.text('In common: Steins;Gate'), findsOneWidget);
    repo.failNextFollow = true;
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Follow'), findsOneWidget);
    await tester.tap(find.text('Follow'));
    await tester.pumpAndSettle();
    expect(find.text('Following'), findsOneWidget);
    expect(repo.follows, [50, 50]);
  });

  testWidgets('fits large text', (tester) async {
    await pump(tester, textScale: 1.6);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Pin friends'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await pump(tester, textScale: 1.6, discover: true);
    expect(tester.takeException(), isNull);
  });
}
