import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/activity_replies_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/stub_graphql_service.dart';

const _activity = FeedActivityItem(
  id: 10,
  kind: FeedActivityKind.text,
  user: SocialUserSummary(id: 2, name: 'asteristicco'),
  createdAt: 100,
  likeCount: 0,
  isLiked: false,
  replyCount: 0,
  text: 'Post de teste',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<AuthViewModel> signedInAuth() async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    return authVm;
  }

  test('syncs replies, then posts, likes and deletes a reply', () async {
    final authVm = await signedInAuth();
    addTearDown(authVm.dispose);
    final graphql = StubGraphqlService();
    final repo = UserRepository(
      graphqlService: graphql,
      mediaRepository: MediaRepository(graphqlService: graphql),
    );
    final told = <int?>[];
    repo.changes.listen(
      (change) => told.add((change as ActivityChanged).replyCount),
    );
    final vm = ActivityRepliesViewModel(
      userRepository: repo,
      authViewModel: authVm,
      initialItem: _activity,
    );
    addTearDown(vm.dispose);

    vm.start();
    expect(vm.isLoading, isFalse, reason: 'no spinner when the feed had 0');
    await pumpEventQueue();
    expect(vm.replies.map((r) => r.id), [301]);
    expect(vm.activity.replyCount, 1);
    expect(told, [1]);

    expect(await vm.submitReply('  Novo comentário  '), isTrue);
    expect(vm.replies.last.text, 'Novo comentário');
    expect(vm.activity.replyCount, 2);
    expect(vm.isOwnReply(vm.replies.last), isTrue);
    expect(vm.isOwnReply(vm.replies.first), isFalse);
    expect(vm.isOwnActivity, isFalse);

    await vm.toggleReplyLike(vm.replies.first);
    expect(vm.replies.first.isLiked, isTrue);
    expect(vm.replies.first.likeCount, 3);

    await vm.deleteReply(vm.replies.last);
    expect(vm.replies.map((r) => r.id), [301]);
    expect(vm.activity.replyCount, 1);
    await pumpEventQueue();
    expect(told, [1, 2, 1]);
  });

  test('keeps the count of the activity while there are more pages', () async {
    final authVm = await signedInAuth();
    addTearDown(authVm.dispose);
    final vm = ActivityRepliesViewModel(
      userRepository: _PagedReplies(FakeMediaRepository()),
      authViewModel: authVm,
      initialItem: _activity.copyWith(replyCount: 62),
    );
    addTearDown(vm.dispose);
    await vm.loadReplies();
    expect(vm.hasNextPage, isTrue);
    expect(vm.activity.replyCount, 62);
  });

  test('rolls back a failed activity like and reports the error', () async {
    final authVm = await signedInAuth();
    addTearDown(authVm.dispose);
    final userRepo = FakeUserRepository(FakeMediaRepository())
      ..failNextLike = true;
    final vm = ActivityRepliesViewModel(
      userRepository: userRepo,
      authViewModel: authVm,
      initialItem: _activity,
    );
    addTearDown(vm.dispose);

    final shown = <bool>[];
    vm.addListener(() => shown.add(vm.activity.isLiked));
    await vm.toggleActivityLike();
    expect(shown.take(2), [true, false]);
    expect(vm.activity.isLiked, isFalse);
    expect(
      vm.actionError,
      isA<AniListException>().having(
        (e) => e.code,
        'code',
        AniListErrorCode.likeActivityFailed,
      ),
    );

    vm.clearActionError();
    expect(vm.actionError, isNull);
  });

  test('turns notifications on, and back off when it fails', () async {
    final authVm = await signedInAuth();
    addTearDown(authVm.dispose);
    final userRepo = _SubscriptionRepository();
    final vm = ActivityRepliesViewModel(
      userRepository: userRepo,
      authViewModel: authVm,
      initialItem: _activity,
    );
    addTearDown(vm.dispose);

    expect(await vm.toggleActivitySubscription(), isTrue);
    expect(vm.activity.isSubscribed, isTrue);

    userRepo.fails = true;
    expect(await vm.toggleActivitySubscription(), isNull);
    expect(vm.activity.isSubscribed, isTrue);
    expect(vm.actionError, isNotNull);
  });

  test('guests cannot reply', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(authVm.dispose);
    final vm = ActivityRepliesViewModel(
      userRepository: FakeUserRepository(FakeMediaRepository()),
      authViewModel: authVm,
      initialItem: _activity,
    );
    addTearDown(vm.dispose);

    expect(await vm.submitReply('oi'), isFalse);
    expect(vm.isSending, isFalse);
  });
}

class _SubscriptionRepository extends FakeUserRepository {
  _SubscriptionRepository() : super(FakeMediaRepository());

  bool fails = false;

  @override
  Future<bool> toggleActivitySubscription(
    int activityId, {
    required bool subscribe,
  }) async {
    if (fails) throw const AniListException(AniListErrorCode.subscribeFailed);
    return subscribe;
  }
}

class _PagedReplies extends FakeUserRepository {
  _PagedReplies(super.mediaRepository);

  @override
  Future<ActivityRepliesPage> getActivityReplies(
    int activityId, {
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
  }) async =>
      const ActivityRepliesPage(items: [], hasNextPage: true, currentPage: 1);
}
