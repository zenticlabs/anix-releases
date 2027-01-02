import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/forum/view_models/forum_thread_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_thread_view.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_image.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_video.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_forum_repository.dart';
import '../../../../helpers/fake_launcher.dart';
import '../../../../helpers/pump.dart';

Future<ForumThreadViewModel> _pump(
  WidgetTester tester,
  FakeForumRepository repository, {
  bool signedIn = true,
  ForumThread? thread,
  int? commentId,
}) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthViewModel(
    authRepository: CountingAuthRepository(
      graphqlService: AniListGraphqlService(),
      storageService: AuthStorageService(),
    ),
    enableDeepLinks: false,
  );
  addTearDown(auth.dispose);
  if (signedIn) await auth.initialize();
  final viewModel = ForumThreadViewModel(
    repository: repository,
    authViewModel: auth,
    thread: thread ?? sampleThread(1),
    commentId: commentId,
  );
  addTearDown(viewModel.dispose);
  await viewModel.load();
  await tester.pumpWidget(
    withProviders(
      authViewModel: auth,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: ForumThreadView(viewModel: viewModel),
      ),
    ),
  );
  await tester.pump();
  return viewModel;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('likes an answer at once, goes back when refused', (
    tester,
  ) async {
    final repository = FakeForumRepository()
      ..comments = [
        sampleComment(1, replies: [sampleComment(2)]),
      ];
    final viewModel = await _pump(tester, repository);
    ForumComment answer() => viewModel.items.single.replies.single;
    // The post's, the comment's and the answer's.
    await tester.tap(find.byIcon(AppIcons.heartOutline).last);
    await tester.pump();
    expect(repository.liked, [2]);
    expect((answer().isLiked, answer().likeCount), (true, 10));
    expect(viewModel.items.single.isLiked, isFalse);
    expect(find.byIcon(AppIcons.heart), findsOneWidget);

    repository.error = const AniListException(AniListErrorCode.offline);
    await expectLater(viewModel.toggleCommentLike(answer()), throwsException);
    expect((answer().isLiked, answer().likeCount), (true, 10));
  });

  testWidgets('a guest is asked to sign in to like', (tester) async {
    final repository = FakeForumRepository()..comments = [sampleComment(1)];
    await _pump(tester, repository, signedIn: false);
    await tester.tap(find.byIcon(AppIcons.heartOutline).last);
    await tester.pump();
    expect(repository.liked, isEmpty);
    expect(find.textContaining('Sign in with your AniList'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('reports a post on its page of the site, not your own', (
    tester,
  ) async {
    final launcher = FakeLauncher();
    UrlLauncherPlatform.instance = launcher;
    final repository = FakeForumRepository()
      ..comments = [
        sampleComment(1, replies: [sampleComment(2)]),
        const ForumComment(id: 3, user: SocialUserSummary(id: 3, name: 'User')),
      ];
    await _pump(tester, repository);
    // The post's, the comment's, the answer's and the viewer's own.
    final dots = find.byTooltip('More options');
    expect(dots, findsNWidgets(4));

    await tester.tap(dots.last);
    await tester.pumpAndSettle();
    expect(find.text('Report'), findsNothing);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    await tester.tap(dots.at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(launcher.opened, isEmpty);

    for (final post in [2, 0]) {
      await tester.tap(dots.at(post));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(find.text('Report this post?'), findsOneWidget);
      await tester.tap(find.text('Continue on the site'));
      await tester.pumpAndSettle();
    }
    expect(launcher.opened, [
      'https://anilist.co/forum/thread/1/comment/2',
      'https://anilist.co/forum/thread/1',
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pictures and videos show in place, not under a spoiler', (
    tester,
  ) async {
    final repository = FakeForumRepository()
      ..comments = [
        sampleComment(
          1,
          body:
              "<p>Look<br><img width='120' src='https://i.example/a.png'>"
              "<img src='http://i.example/unsafe.png'>"
              "<span class='markdown_spoiler'><span>"
              "<img src='https://i.example/b.png'></span></span></p>"
              "<div class='youtube' id='js9ECe56L4s'></div>",
        ),
      ];
    await _pump(tester, repository);
    final images = tester.widgetList<PostImage>(find.byType(PostImage));
    expect(
      [for (final i in images) (i.url, i.width)],
      [('https://i.example/a.png', 120)],
    );
    expect(find.byType(PostVideo), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);

    await tester.tapOnText(find.textRange.ofSubstring('Spoiler, tap to show'));
    await tester.pump();
    expect(find.byType(PostImage), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  test('reads the video of any YouTube address', () {
    for (final url in [
      'https://youtu.be/js9ECe56L4s',
      'https://www.youtube.com/watch?v=js9ECe56L4s&t=3',
      'https://m.youtube.com/shorts/js9ECe56L4s',
    ]) {
      expect(youtubeId(url), 'js9ECe56L4s', reason: url);
    }
    expect(youtubeId('https://files.catbox.moe/g2fzqp.mp4'), isNull);
  });

  testWidgets('answers are indented, spoilers stay covered', (tester) async {
    ForumComment nested(int id) =>
        sampleComment(id, replies: [if (id < 8) nested(id + 1)]);
    final repository = FakeForumRepository()
      ..comments = [
        nested(1),
        sampleComment(
          9,
          body:
              "<p><span class='markdown_spoiler'><span>He dies</span></span></p>",
        ),
      ];
    await _pump(tester, repository);
    await tester.tap(find.textContaining('more replies'));
    await tester.pumpAndSettle();
    expect(find.text('The post.'), findsOneWidget);
    double left(int id) => tester.getTopLeft(find.text('Comment $id')).dx;
    expect(left(2), greaterThan(left(1)));
    // The deepest ones keep their width.
    expect(left(8), left(3));
    // Their place no longer tells whom they answer, so they say it.
    expect(find.textContaining('reader4 › reader3'), findsOneWidget);
    expect(find.textContaining('reader3 › '), findsNothing);

    expect(find.textContaining('He dies'), findsNothing);
    await tester.tapOnText(find.textRange.ofSubstring('Spoiler, tap to show'));
    await tester.pump();
    expect(find.textContaining('He dies'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  const linked = ForumThread(
    id: 5,
    title: '',
    user: SocialUserSummary(id: 0, name: ''),
  );

  testWidgets('a link to a comment opens on its conversation', (tester) async {
    final repository = FakeForumRepository()
      ..comments = [sampleComment(1), sampleComment(2)];
    await _pump(tester, repository, thread: linked, commentId: 2);
    expect(find.text('Thread 5'), findsOneWidget);
    expect(find.text('Comment 1'), findsNothing);
    expect(find.text('Comment 2'), findsOneWidget);
    await tester.tap(find.text('See all comments'));
    await tester.pumpAndSettle();
    expect(find.text('Comment 1'), findsOneWidget);
    expect(find.text('See all comments'), findsNothing);
  });

  testWidgets('says when a linked thread is gone', (tester) async {
    final repository = FakeForumRepository()
      ..error = const AniListException(AniListErrorCode.threadNotFound);
    await _pump(tester, repository, thread: linked);
    expect(find.text('Discussion not found.'), findsOneWidget);
  });

  testWidgets('the post stays when the comments fail', (tester) async {
    final repository = FakeForumRepository()
      ..error = const AniListException(AniListErrorCode.offline);
    final viewModel = await _pump(tester, repository);
    expect(find.text('The post.'), findsOneWidget);
    expect(find.text('Comment 1'), findsNothing);

    repository
      ..error = null
      ..comments = [sampleComment(1)];
    await viewModel.load();
    await tester.pump();
    expect(find.text('Comment 1'), findsOneWidget);
  });

  /// Writes [text] in the sheet that is open and sends it, taking the terms.
  Future<void> send(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    final terms = find.text('Accept the terms and continue');
    if (terms.evaluate().isEmpty) return;
    await tester.tap(terms);
    await tester.pumpAndSettle();
  }

  testWidgets('answers the thread and a comment', (tester) async {
    final repository = FakeForumRepository()..comments = [sampleComment(1)];
    final viewModel = await _pump(tester, repository);
    // The bar's comes last.
    await tester.tap(find.text('Reply').last);
    await tester.pumpAndSettle();
    expect(find.text('The post.'), findsNWidgets(2));
    await send(tester, 'My answer');
    expect(repository.posted, [('My answer', null)]);
    expect(find.text('My answer'), findsOneWidget);
    expect(viewModel.thread.replyCount, 8);

    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.tap(find.text('Reply').first);
    await tester.pumpAndSettle();
    expect(find.text('Comment 1'), findsNWidgets(2));
    await send(tester, 'Another');
    expect(repository.posted.last, ('Another', 1));
    expect(viewModel.items.single.replies.single.blocks, isNotEmpty);
    expect(find.text('Another'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('keeps what was written when it is not posted', (tester) async {
    final repository = FakeForumRepository();
    await _pump(tester, repository);
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    repository.error = const AniListException(AniListErrorCode.offline);
    await send(tester, 'Not lost');
    expect(repository.posted, isEmpty);
    expect(find.text('Send'), findsOneWidget);
    Navigator.of(tester.element(find.text('Send'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    expect(find.text('Not lost'), findsOneWidget);
  });

  testWidgets('marks the text and shows how it will look', (tester) async {
    await _pump(tester, FakeForumRepository());
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'He ');
    await tester.tap(find.byTooltip('Spoiler'));
    await tester.pump();
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'He ~!!~');
    expect(field.controller!.selection.baseOffset, 5);
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Shown: He'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('He ~!!~'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a guest is asked to sign in to reply', (tester) async {
    await _pump(tester, FakeForumRepository(), signedIn: false);
    await tester.tap(find.text('Reply'));
    await tester.pump();
    expect(find.byType(TextField), findsNothing);
    expect(find.textContaining('to reply.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a locked thread says so and takes no answers', (tester) async {
    final repository = FakeForumRepository()..comments = [sampleComment(1)];
    await _pump(
      tester,
      repository,
      thread: const ForumThread(
        id: 1,
        title: 'Rules',
        user: SocialUserSummary(id: 41, name: 'mod'),
        isLocked: true,
      ),
    );
    expect(find.text('Reply'), findsNothing);
    expect(find.textContaining('Locked'), findsOneWidget);
  });

  testWidgets('copies the words of a comment', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final repository = FakeForumRepository()..comments = [sampleComment(1)];
    await _pump(tester, repository);
    await tester.tap(find.byTooltip('More options').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy text'));
    await tester.pumpAndSettle();
    expect(copied, 'Comment 1');
    expect(find.text('Text copied'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('deletes your own comment after asking', (tester) async {
    const own = SocialUserSummary(id: 3, name: 'User');
    final repository = FakeForumRepository()
      ..comments = [
        sampleComment(
          1,
          replies: [
            ForumComment(
              id: 5,
              user: own,
              blocks: parseReviewHtml('<p>Mine</p>'),
            ),
          ],
        ),
      ];
    final viewModel = await _pump(tester, repository);
    await tester.tap(find.byTooltip('More options').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete comment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(repository.deleted, [5]);
    expect(find.text('Mine'), findsNothing);
    expect(find.text('Comment 1'), findsOneWidget);
    expect(viewModel.thread.replyCount, 6);
  });

  testWidgets('a thread from the list loads its post', (tester) async {
    await _pump(tester, FakeForumRepository(), thread: listedThread(4));
    expect(find.text('Thread 4'), findsOneWidget);
    expect(find.text('The post.'), findsOneWidget);
  });

  testWidgets('the bell follows the thread, and goes back when refused', (
    tester,
  ) async {
    final repository = FakeForumRepository();
    final viewModel = await _pump(tester, repository);
    await tester.tap(find.byTooltip('Get notified of new comments'));
    await tester.pump();
    expect(viewModel.isFollowed, isTrue);
    expect(find.text("You'll be notified of new comments"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    repository.error = const AniListException(AniListErrorCode.offline);
    await tester.tap(find.byTooltip('Stop notifications of this discussion'));
    await tester.pump();
    expect(viewModel.isFollowed, isTrue);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a guest sees no bell', (tester) async {
    await _pump(tester, FakeForumRepository(), signedIn: false);
    expect(find.byTooltip('Get notified of new comments'), findsNothing);
  });

  testWidgets('puts the newest comments first, the viewer\'s own too', (
    tester,
  ) async {
    final repository = FakeForumRepository()
      ..comments = [sampleComment(1), sampleComment(2)];
    final viewModel = await _pump(tester, repository);
    await viewModel.postReply('Mine');
    List<int> ids() => [for (final c in viewModel.comments) c.id];
    expect(ids(), [1, 2, 901]);
    await tester.tap(find.text('Newest'));
    await tester.pumpAndSettle();
    expect(ids(), [901, 2, 1]);
    double top(int id) => tester.getTopLeft(find.text('Comment $id')).dy;
    expect(top(2), lessThan(top(1)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a single comment has no order to pick', (tester) async {
    await _pump(tester, FakeForumRepository()..comments = [sampleComment(1)]);
    expect(find.text('Newest'), findsNothing);
  });

  testWidgets('the bar takes the title when it scrolls away', (tester) async {
    await _pump(
      tester,
      FakeForumRepository()
        ..comments = [for (var id = 1; id < 30; id++) sampleComment(id)],
      thread: ForumThread(
        id: 1,
        title: '[Spoilers] Frieren - Episode 4 Discussion',
        user: const SocialUserSummary(id: 41, name: 'author'),
        blocks: parseReviewHtml('<p>The post.</p>'),
      ),
    );
    expect(find.text('Discussion'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Discussion'), findsNothing);
    expect(find.text('Frieren - Episode 4 Discussion'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long conversation opens in place and folds again', (
    tester,
  ) async {
    final repository = FakeForumRepository()
      ..comments = [
        sampleComment(
          1,
          replies: [for (var id = 2; id < 32; id++) sampleComment(id)],
        ),
        sampleComment(40),
      ];
    await _pump(tester, repository);
    expect(find.text('Comment 3'), findsOneWidget);
    expect(find.text('Comment 4'), findsNothing);
    expect(find.text('Comment 40'), findsOneWidget);

    await tester.tap(find.text('See 28 more replies'));
    await tester.pumpAndSettle();
    expect(find.text('Comment 4'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Show less'),
      600,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show less'));
    await tester.pumpAndSettle();
    // Back at the comment, not lost further down.
    expect(find.text('Comment 1').hitTestable(), findsOneWidget);
    expect(find.text('See 28 more replies'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("the viewer's answer is not left under the fold", (tester) async {
    final answers = [for (var id = 2; id < 8; id++) sampleComment(id)];
    final repository = FakeForumRepository()
      ..comments = [sampleComment(1, replies: answers)];
    await _pump(tester, repository);
    expect(find.text('Comment 7'), findsNothing);
    await tester.tap(find.text('Reply').at(1));
    await tester.pumpAndSettle();
    await send(tester, 'Mine');
    expect(repository.posted, [('Mine', 2)]);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(find.text('Comment 7'), findsOneWidget);
  });

  testWidgets('a link shows its conversation whole', (tester) async {
    final repository = FakeForumRepository()
      ..comments = [
        sampleComment(
          1,
          replies: [for (var id = 2; id < 8; id++) sampleComment(id)],
        ),
      ];
    await _pump(tester, repository, commentId: 7);
    expect(find.text('Comment 7'), findsOneWidget);
    expect(find.text('Show less'), findsNothing);
  });
}
