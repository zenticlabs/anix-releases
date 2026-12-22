import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/features/profile/view_models/character_detail_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_media_repository.dart';

class _CharacterUserRepository extends UserRepository {
  _CharacterUserRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: FakeMediaRepository(),
      );

  bool failCharacter = false;

  @override
  Future<CharacterDetail> getCharacterDetail(int characterId) async {
    if (failCharacter) throw Exception('boom');
    return CharacterDetail(id: characterId, name: 'Frieren');
  }
}

void main() {
  test('character detail loads, or keeps the error', () async {
    final repo = _CharacterUserRepository();
    final vm = CharacterDetailViewModel(userRepository: repo, characterId: 5);
    addTearDown(vm.dispose);
    expect(vm.isLoading, isTrue);
    await vm.load();
    expect(vm.detail?.name, 'Frieren');
    expect(vm.isLoading, isFalse);

    repo.failCharacter = true;
    final failing = CharacterDetailViewModel(
      userRepository: repo,
      characterId: 6,
    );
    addTearDown(failing.dispose);
    await failing.load();
    expect(failing.detail, isNull);
    expect(failing.error, isA<Exception>());
  });

  test('retrying a failed load clears the error and loads again', () async {
    final repo = _CharacterUserRepository()..failCharacter = true;
    final vm = CharacterDetailViewModel(userRepository: repo, characterId: 7);
    addTearDown(vm.dispose);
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
}
