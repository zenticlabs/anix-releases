import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/views/notification_settings_view.dart';
import 'package:anix/ui/features/notifications/views/notifications_view.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_forum_repository.dart';
import '../../../../helpers/fake_notification_repository.dart';
import '../../../../helpers/fake_user_repository.dart';
import '../../../../helpers/pump.dart';

void main() {
  testWidgets(
    'NotificationsView and NotificationSettingsView render cleanly under 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final graphql = AniListGraphqlService();
      final mediaRepo = MediaRepository(graphqlService: graphql);
      final userRepo = FakeUserRepository(mediaRepo);
      final notificationRepo = FakeNotificationRepository();
      final authVm = AuthViewModel(
        authRepository: SignedInAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final myListVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );
      final profileVm = ProfileViewModel(
        userRepository: userRepo,
        authViewModel: authVm,
      );
      final notificationsVm = NotificationsViewModel(
        notificationRepository: notificationRepo,
        authViewModel: authVm,
      );

      Widget wrapScaled(Widget child) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: MaterialApp(theme: AppTheme.dark, home: child),
      );

      await tester.pumpWidget(
        wrapScaled(NotificationsView(viewModel: notificationsVm)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Notifications'), findsOneWidget);
      expect(find.textContaining('Gintama'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        wrapScaled(NotificationSettingsView(viewModel: notificationsVm)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('New episodes airing'), findsOneWidget);
      expect(find.text('New seasons and related'), findsOneWidget);
      expect(find.text('Activities you follow'), findsOneWidget);
      expect(find.text('Likes'), findsOneWidget);
      expect(find.text('Mentions (@you)'), findsOneWidget);
      expect(find.text('New followers'), findsOneWidget);
      expect(find.text('Mídias mescladas'), findsNothing);
      expect(find.text('Mídias removidas'), findsNothing);
      expect(find.text('Alterações de dados na lista'), findsNothing);
      expect(find.text('Mensagens no perfil'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Likes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Likes'));
      await tester.pumpAndSettle();

      expect(notificationsVm.preferences?.isEnabled('ACTIVITY_LIKE'), isFalse);
      expect(
        notificationsVm.preferences?.isEnabled('ACTIVITY_REPLY_LIKE'),
        isFalse,
      );
      // Hidden options remain intact on the backend object.
      expect(notificationsVm.preferences?.isEnabled('MEDIA_MERGE'), isTrue);
      expect(notificationsVm.preferences?.isEnabled('MEDIA_DELETION'), isTrue);

      notificationsVm.dispose();
      myListVm.dispose();
      profileVm.dispose();
      authVm.dispose();
      graphql.close();
    },
  );

  testWidgets('one of the forum opens its conversation', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = AuthViewModel(
      authRepository: SignedInAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    await auth.initialize();
    final notifications = FakeNotificationRepository();
    notifications.allItems.insert(
      0,
      AppNotification.fromJson({
        'id': 104,
        'type': 'THREAD_COMMENT_REPLY',
        'commentId': 2,
        'thread': {'id': 5},
        'createdAt': 1700001100,
        'user': {'id': 11, 'name': 'carol'},
      })!,
    );
    final viewModel = NotificationsViewModel(
      notificationRepository: notifications,
      authViewModel: auth,
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      withProviders(
        authViewModel: auth,
        child: Provider<ForumRepository>.value(
          value: FakeForumRepository()
            ..comments = [sampleComment(1), sampleComment(2)],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NotificationsView(viewModel: viewModel),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('replied to you in the forum'));
    await tester.pumpAndSettle();
    expect(find.text('Thread 5'), findsOneWidget);
    expect(find.text('Comment 2'), findsOneWidget);
    expect(find.text('Comment 1'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
