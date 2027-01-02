import 'dart:async';

import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/activity_replies_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/held_user_repository.dart';
import '../../../../helpers/sample_entries.dart';

const _refused = AniListException(AniListErrorCode.offline);
const _liked = (isLiked: true, likeCount: 1);

/// AniList's answers come in any order, and the viewer keeps tapping: an
/// answer changes only what was asked, never what came after the question.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late HeldUserRepository repo;
  late FakeMediaRepository media;
  late AuthViewModel auth;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = HeldUserRepository();
    media = FakeMediaRepository();
    auth = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await auth.signInWithToken(token: 'tok');
    addTearDown(auth.dispose);
  });

  FeedViewModel newFeed() {
    final vm = FeedViewModel(
      userRepository: repo,
      mediaRepository: media,
      authViewModel: auth,
    );
    addTearDown(vm.dispose);
    return vm;
  }

  group('feed', () {
    FeedActivityItem second(FeedViewModel vm) =>
        vm.activities.firstWhere((a) => a.id == 2);

    test('a late like keeps the notifications turned on meanwhile', () async {
      final vm = newFeed();
      await vm.loadFeed();
      final like = vm.toggleLike(second(vm));
      final bell = vm.toggleSubscription(second(vm));
      repo.subscription.complete(true);
      await bell;
      repo.like.complete(_liked);
      await like;
      await pumpEventQueue();
      expect(second(vm).isLiked, isTrue);
      expect(second(vm).isSubscribed, isTrue);
    });

    test('a refused like goes back though the bell answers later', () async {
      final vm = newFeed();
      await vm.loadFeed();
      final like = vm.toggleLike(second(vm));
      final bell = vm.toggleSubscription(second(vm));
      final refused = expectLater(like, throwsA(_refused));
      repo.like.completeError(_refused);
      await refused;
      repo.subscription.complete(true);
      await bell;
      await pumpEventQueue();
      expect(second(vm).isLiked, isFalse);
      expect(second(vm).likeCount, 0);
    });

    test('a post made while the feed loads stays', () async {
      final vm = newFeed();
      await vm.loadFeed();
      final answer = Completer<FeedActivitiesPage>();
      repo.feedAnswers.add(answer);
      final load = vm.loadFeed(force: true);
      await vm.postTextStatus('hello there');
      answer.complete(repo.page(repo.activities));
      await load;
      expect(vm.activities.map((a) => a.id), [9, 3, 2, 1]);
    });

    test('a like and a deletion made while it loads stay', () async {
      final vm = newFeed();
      await vm.loadFeed();
      final answer = Completer<FeedActivitiesPage>();
      repo.feedAnswers.add(answer);
      final load = vm.loadFeed(force: true);
      repo.like.complete(_liked);
      repo.deletion.complete();
      await vm.toggleLike(second(vm));
      await vm.deleteActivity(vm.activities.firstWhere((a) => a.id == 3));
      answer.complete(repo.page(repo.activities));
      await load;
      expect(vm.activities.map((a) => a.id), [2, 1]);
      expect(second(vm).isLiked, isTrue);
    });

    test(
      'a refused deletion shows it once, though a load brought it',
      () async {
        final vm = newFeed();
        await vm.loadFeed();
        final refused = expectLater(
          vm.deleteActivity(second(vm)),
          throwsA(_refused),
        );
        await vm.loadFeed(force: true);
        repo.deletion.completeError(_refused);
        await refused;
        expect(vm.activities.map((a) => a.id), [3, 2, 1]);
      },
    );

    test('the next load is believed over an earlier like', () async {
      final vm = newFeed();
      await vm.loadFeed();
      repo.like.complete(_liked);
      await vm.toggleLike(second(vm));
      await pumpEventQueue();
      // Taken back on the site.
      await vm.loadFeed(force: true);
      expect(second(vm).isLiked, isFalse);
    });

    test('a like and a post made while the newest are read stay', () async {
      final vm = newFeed();
      await vm.loadFeed();
      media.tellSaved(sampleEntry());
      await pumpEventQueue();
      final answer = Completer<FeedActivitiesPage>();
      repo.feedAnswers.add(answer);
      final reading = vm.refreshLatestIfStale();
      repo.like.complete(_liked);
      await vm.toggleLike(second(vm));
      await vm.postTextStatus('hello there');
      answer.complete(
        repo.page([HeldUserRepository.item(4), ...repo.activities]),
      );
      await reading;
      expect(vm.activities.map((a) => a.id), [9, 4, 3, 2, 1]);
      expect(second(vm).isLiked, isTrue);
    });

    test('a failed load leaves the newest activities to be read', () async {
      final vm = newFeed();
      await vm.loadFeed();
      media.tellSaved(sampleEntry());
      await pumpEventQueue();
      final answer = Completer<FeedActivitiesPage>();
      repo.feedAnswers.add(answer);
      final load = vm.loadFeed(force: true);
      answer.completeError(_refused);
      await load;
      repo.activities = [HeldUserRepository.item(4), ...repo.activities];
      await vm.refreshLatestIfStale();
      expect(vm.activities.first.id, 4);
    });
  });

  group('replies', () {
    const reply = ActivityReplyItem(
      id: 50,
      activityId: 2,
      user: SocialUserSummary(id: 1, name: 'TestUser'),
      text: 'mine',
      createdAt: 9,
      likeCount: 0,
      isLiked: false,
    );
    const older = ActivityReplyItem(
      id: 40,
      activityId: 2,
      user: SocialUserSummary(id: 2, name: 'Alice'),
      text: 'older',
      createdAt: 1,
      likeCount: 0,
      isLiked: false,
    );
    ActivityRepliesPage page(List<ActivityReplyItem> items) =>
        ActivityRepliesPage(items: items, hasNextPage: false, currentPage: 1);

    ActivityRepliesViewModel newReplies() {
      final vm = ActivityRepliesViewModel(
        userRepository: repo,
        authViewModel: auth,
        initialItem: HeldUserRepository.item(2, replyCount: 1),
      );
      addTearDown(vm.dispose);
      return vm;
    }

    test('a reply sent while they load stays', () async {
      final first = Completer<ActivityRepliesPage>();
      repo.replyAnswers.addAll([
        first,
        Completer()..complete(page([older, reply])),
      ]);
      final vm = newReplies()..start();
      repo.post.complete(reply);
      expect(await vm.submitReply('mine'), isTrue);
      first.complete(page([older]));
      await pumpEventQueue();
      expect(vm.replies.map((r) => r.id), [40, 50]);
      expect(vm.activity.replyCount, 2);
      expect(vm.isLoading, isFalse);
    });

    test('a late like keeps the notifications turned on meanwhile', () async {
      final vm = newReplies();
      final like = vm.toggleActivityLike();
      final bell = vm.toggleActivitySubscription();
      repo.subscription.complete(true);
      await bell;
      repo.like.complete(_liked);
      await like;
      expect(vm.activity.isLiked, isTrue);
      expect(vm.activity.isSubscribed, isTrue);
    });
  });

  group('profile', () {
    Future<ProfileViewModel> newProfile() async {
      final vm = ProfileViewModel(userRepository: repo, authViewModel: auth);
      addTearDown(vm.dispose);
      await vm.loadProfile();
      return vm;
    }

    test('a late like keeps the replies counted meanwhile', () async {
      final vm = await newProfile();
      final like = vm.toggleLike(vm.data!.activities[1]);
      repo.reportReplyCount(2, 5);
      await pumpEventQueue();
      repo.like.complete(_liked);
      await like;
      await pumpEventQueue();
      expect(vm.data!.activities[1].isLiked, isTrue);
      expect(vm.data!.activities[1].replyCount, 5);
    });

    test('a refused deletion puts back only what it took', () async {
      final vm = await newProfile();
      final deletion = vm.deleteActivity(vm.data!.activities.first);
      final refused = expectLater(deletion, throwsA(_refused));
      repo.like.complete(_liked);
      await vm.toggleLike(vm.data!.activities.first);
      await pumpEventQueue();
      repo.deletion.completeError(_refused);
      await refused;
      expect(vm.data!.activities.map((a) => a.id), [3, 2, 1]);
      expect(vm.data!.activities[1].isLiked, isTrue);
    });
  });
}
