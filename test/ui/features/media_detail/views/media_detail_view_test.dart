import 'dart:async';

import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/fake_user_repository.dart';

class _PendingDetailsRepository extends RaceFakeMediaRepository {
  final details = Completer<Media>();

  @override
  Future<Media> getMediaDetails(int mediaId, {bool forceRefresh = false}) =>
      details.future;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the related content after a cover hero flight', (
    tester,
  ) async {
    // Tall enough that the lazily built list reaches the related content.
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final mediaRepo = RaceFakeMediaRepository();
    final userRepo = RaceFakeUserRepository(mediaRepo);
    final authVm = AuthViewModel(
      authRepository: CountingAuthRepository(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      ),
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

    const cover = Hero(tag: 'cover', child: SizedBox(width: 60, height: 90));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                cover,
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Stack(
                        children: [
                          MediaDetailView(
                            viewModel: MediaDetailViewModel(
                              mediaRepository: mediaRepo,
                              userRepository: userRepo,
                              authViewModel: authVm,
                              initialMedia: const Media(
                                id: 50,
                                type: MediaType.anime,
                                title: MediaTitle(userPreferred: 'Frieren'),
                              ),
                            ),
                            authViewModel: authVm,
                            myListViewModel: myListVm,
                            profileViewModel: profileVm,
                          ),
                          // A matching hero makes the route build offstage
                          // first, as a flying MediaCover does.
                          cover,
                        ],
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(MediaDetailRelatedContent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says there is no synopsis only once the details arrive', (
    tester,
  ) async {
    const media = Media(
      id: 50,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Frieren'),
    );
    final mediaRepo = _PendingDetailsRepository();
    final userRepo = RaceFakeUserRepository(mediaRepo);
    final authVm = AuthViewModel(
      authRepository: CountingAuthRepository(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      ),
      enableDeepLinks: false,
    );
    await authVm.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: MediaDetailView(
          viewModel: MediaDetailViewModel(
            mediaRepository: mediaRepo,
            userRepository: userRepo,
            authViewModel: authVm,
            initialMedia: media,
          ),
          authViewModel: authVm,
          myListViewModel: MyListViewModel(
            mediaRepository: mediaRepo,
            authViewModel: authVm,
          ),
          profileViewModel: ProfileViewModel(
            userRepository: userRepo,
            authViewModel: authVm,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No synopsis available.'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    mediaRepo.details.complete(media);
    await tester.pumpAndSettle();
    expect(find.text('No synopsis available.'), findsOneWidget);
  });
}
