import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/people/view_models/character_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';

class _CharacterUserRepository extends UserRepository {
  _CharacterUserRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: FakeMediaRepository(),
      );

  bool failCharacter = false;

  bool failFavourite = false;
  final List<bool> saved = [];

  @override
  Future<void> setFavouriteCharacter(
    UserCharacterFavourite character, {
    required bool favourite,
  }) async {
    if (failFavourite) throw Exception('boom');
    saved.add(favourite);
  }

  @override
  Future<CharacterDetail> getCharacterDetail(int characterId) async {
    if (failCharacter) throw Exception('boom');
    return CharacterDetail(id: characterId, name: 'Frieren', favourites: 9);
  }
}

CharacterDetailViewModel _viewModel(
  _CharacterUserRepository repo,
  int characterId, {
  AuthViewModel? auth,
}) {
  final authViewModel =
      auth ??
      AuthViewModel(
        authRepository: FakeAuthRepository(),
        enableDeepLinks: false,
      );
  if (auth == null) addTearDown(authViewModel.dispose);
  final vm = CharacterDetailViewModel(
    userRepository: repo,
    authViewModel: authViewModel,
    characterId: characterId,
  );
  addTearDown(vm.dispose);
  return vm;
}

void main() {
  test('character detail loads, or keeps the error', () async {
    final repo = _CharacterUserRepository();
    final vm = _viewModel(repo, 5);
    expect(vm.isLoading, isTrue);
    await vm.load();
    expect(vm.detail?.name, 'Frieren');
    expect(vm.isLoading, isFalse);

    repo.failCharacter = true;
    final failing = _viewModel(repo, 6);
    await failing.load();
    expect(failing.detail, isNull);
    expect(failing.error, isA<Exception>());
  });

  test('retrying a failed load clears the error and loads again', () async {
    final repo = _CharacterUserRepository()..failCharacter = true;
    final vm = _viewModel(repo, 7);
    await vm.load();
    expect(vm.error, isNotNull);

    repo.failCharacter = false;
    final retry = vm.load();
    expect(vm.isLoading, isTrue);
    expect(vm.error, isNull);
    await retry;
    expect(vm.detail?.name, 'Frieren');
    expect(vm.isLoading, isFalse);
  });

  test('the heart shows at once and goes back when AniList refuses', () async {
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository()..lastSignedToken = 'token',
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    await auth.initialize();
    final repo = _CharacterUserRepository();
    final vm = _viewModel(repo, 5, auth: auth);
    await vm.load();

    final saving = vm.toggleFavourite();
    expect(vm.detail!.isFavourite, isTrue);
    expect(vm.detail!.favourites, 10);
    await saving;
    expect(repo.saved, [true]);

    repo.failFavourite = true;
    await expectLater(vm.toggleFavourite(), throwsException);
    expect(vm.detail!.isFavourite, isTrue);
    expect(vm.detail!.favourites, 10);
  });
}
