import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/activity_replies_view_model.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/pump.dart';
import '../../../../helpers/stub_graphql_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'ActivityRepliesSheet loads replies, posts comment and updates count',
    (WidgetTester tester) async {
      final authVm = AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final graphql = StubGraphqlService();
      final userRepo = UserRepository(
        graphqlService: graphql,
        mediaRepository: MediaRepository(graphqlService: graphql),
      );

      int? replyCount;
      userRepo.changes.listen(
        (change) => replyCount = (change as ActivityChanged).replyCount,
      );
      const item = FeedActivityItem(
        id: 10,
        kind: FeedActivityKind.text,
        user: SocialUserSummary(id: 2, name: 'asteristicco'),
        createdAt: 100,
        likeCount: 0,
        isLiked: false,
        replyCount: 0,
        text: 'Post de teste',
      );

      await authVm.acceptPostingTerms();
      await tester.pumpWidget(
        withProviders(
          authViewModel: authVm,
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
            home: Scaffold(
              body: ActivityRepliesSheet(
                viewModel: ActivityRepliesViewModel(
                  initialItem: item,
                  userRepository: userRepo,
                  authViewModel: authVm,
                ),
              ),
            ),
          ),
        ),
      );
      // With replyCount == 0, empty state renders immediately without spinner.
      expect(find.text('No comments yet'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await tester.pumpAndSettle();

      expect(find.text('Ótimo episódio!'), findsOneWidget);
      expect(replyCount, 1);

      await tester.enterText(find.byType(TextField), 'Novo comentário');
      await tester.pump();
      await tester.tap(find.byIcon(AppIcons.send));
      await tester.pumpAndSettle();

      expect(find.text('Novo comentário'), findsOneWidget);
      expect(replyCount, 2);
    },
  );

  testWidgets(
    'ActivityRepliesSheet renders inline action error when reply submission fails',
    (tester) async {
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

      const item = FeedActivityItem(
        id: 123,
        kind: FeedActivityKind.text,
        user: SocialUserSummary(id: 1, name: 'Neko'),
        createdAt: 100,
        likeCount: 0,
        isLiked: false,
        replyCount: 0,
        text: 'olá',
      );

      await authVm.acceptPostingTerms();
      await tester.pumpWidget(
        withProviders(
          authViewModel: authVm,
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
            home: Scaffold(
              body: ActivityRepliesSheet(
                viewModel: ActivityRepliesViewModel(
                  initialItem: item,
                  userRepository: userRepo,
                  authViewModel: authVm,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(find.byType(TextField), 'Novo comentário');
      await tester.pump();
      await tester.tap(find.byIcon(AppIcons.send));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining("Couldn't post the comment."), findsOneWidget);
      expect(tester.takeException(), isNull);

      authVm.dispose();
      graphql.close();
    },
  );

  testWidgets('the first comment asks for the terms', (tester) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final graphql = StubGraphqlService();
    final userRepo = UserRepository(
      graphqlService: graphql,
      mediaRepository: MediaRepository(graphqlService: graphql),
    );
    await tester.pumpWidget(
      withProviders(
        authViewModel: authVm,
        child: MaterialApp(
          theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
          home: Scaffold(
            body: ActivityRepliesSheet(
              viewModel: ActivityRepliesViewModel(
                initialItem: const FeedActivityItem(
                  id: 10,
                  kind: FeedActivityKind.text,
                  user: SocialUserSummary(id: 2, name: 'asteristicco'),
                  createdAt: 100,
                  likeCount: 0,
                  isLiked: false,
                  replyCount: 0,
                  text: 'Post',
                ),
                userRepository: userRepo,
                authViewModel: authVm,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Novo comentário');
    await tester.pump();
    await tester.tap(find.byIcon(AppIcons.send));
    await tester.pumpAndSettle();
    expect(find.text('Before you post'), findsOneWidget);
    expect(await authVm.postingTermsAccepted(), isFalse);
    await tester.tap(find.text('Accept the terms and continue'));
    await tester.pumpAndSettle();
    expect(await authVm.postingTermsAccepted(), isTrue);
    expect(find.text('Novo comentário'), findsOneWidget);

    authVm.dispose();
  });
}
