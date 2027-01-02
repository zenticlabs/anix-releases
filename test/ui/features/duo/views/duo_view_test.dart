import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:anix/ui/features/duo/views/duo_view.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'DuoView shows common genres, shared filters, and exclusive quick plan',
    (WidgetTester tester) async {
      final authRepo = FakeAuthRepository();
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      await authVm.signInWithToken(token: 'tok');

      final mediaRepo = FakeMediaRepository();
      final userRepo = FakeUserRepository(mediaRepo);
      final myListVm = MyListViewModel(
        mediaRepository: mediaRepo,
        authViewModel: authVm,
      );

      const sharedMedia = Media(
        id: 10,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Fullmetal Alchemist'),
        genres: ['Action', 'Adventure'],
        episodes: 64,
      );
      const friendExclusive = Media(
        id: 20,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Monster'),
        genres: ['Mystery'],
        episodes: 74,
      );
      const myExclusive = Media(
        id: 30,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Ping Pong'),
        genres: ['Sports'],
        episodes: 11,
      );

      userRepo.customComparison = DuoComparison.compute(
        me: const UserProfile(id: 1, name: 'Me'),
        friend: const UserProfile(id: 2, name: 'Friend'),
        myEntries: const [
          MediaListEntry(
            id: 1,
            mediaId: 10,
            status: MediaListStatus.completed,
            score: 9.0,
            progress: 64,
            media: sharedMedia,
          ),
          MediaListEntry(
            id: 2,
            mediaId: 30,
            status: MediaListStatus.completed,
            score: 8.5,
            progress: 11,
            media: myExclusive,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 3,
            mediaId: 10,
            status: MediaListStatus.completed,
            score: 9.0,
            progress: 64,
            media: sharedMedia,
          ),
          MediaListEntry(
            id: 4,
            mediaId: 20,
            status: MediaListStatus.completed,
            score: 9.5,
            progress: 74,
            media: friendExclusive,
          ),
        ],
      );

      final duoVm = DuoViewModel(
        userRepository: userRepo,
        mediaRepository: mediaRepo,
        authViewModel: authVm,
        targetUsername: 'Friend',
      );
      addTearDown(duoVm.dispose);

      await tester.binding.setSurfaceSize(const Size(430, 932));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: DuoView(
            viewModel: duoVm,
            authViewModel: authVm,
            myListViewModel: myListVm,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Action'), findsOneWidget);
      expect(find.text('In scores'), findsOneWidget);
      expect(find.text('In Common (1)'), findsOneWidget);

      await tester.tap(find.text('affinity'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Score alignment'), findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('In Common (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('In Common (1)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Fullmetal Alchemist'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Fullmetal Alchemist'), findsOneWidget);
      // Both gave it a 9: the scores sit face to face.
      expect(find.text('Same score'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Exclusive (1)'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Exclusive (1)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Monster'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Monster'), findsOneWidget);

      await tester.longPress(find.text('Monster'));
      await tester.pumpAndSettle();
      expect(mediaRepo.saveCalls, 1);
      expect(find.text('Ping Pong'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Stats'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Stats'));
      await tester.pumpAndSettle();
      expect(find.text('Side by side'), findsOneWidget);
      expect(find.text('Monster'), findsNothing);
    },
  );

  testWidgets('pulling down reads the comparison again', (tester) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final mediaRepo = FakeMediaRepository();
    final userRepo = FakeUserRepository(mediaRepo);
    final duoVm = DuoViewModel(
      userRepository: userRepo,
      mediaRepository: mediaRepo,
      authViewModel: authVm,
      targetUsername: 'rafa',
    );
    addTearDown(duoVm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: DuoView(
          viewModel: duoVm,
          authViewModel: authVm,
          myListViewModel: MyListViewModel(
            mediaRepository: mediaRepo,
            authViewModel: authVm,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      900,
    );
    await tester.pumpAndSettle();
    expect(userRepo.comparisonsForced, [false, true]);
  });
}
