import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/forum/view_models/forum_thread_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_thread_view.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_image.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_video.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_forum_repository.dart';
import '../../../../helpers/fake_launcher.dart';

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
    MaterialApp(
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
    // The post's, the comment's and the answer's: not the viewer's own.
    final flags = find.byTooltip('Report');
    expect(flags, findsNWidgets(3));

    await tester.tap(flags.last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(launcher.opened, isEmpty);

    for (final flag in [flags.last, flags.first]) {
      await tester.tap(flag);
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
}
