import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/ui/features/people/view_models/person_detail_view_model.dart';

class CharacterDetailViewModel extends PersonDetailViewModel<CharacterDetail> {
  CharacterDetailViewModel({
    required this._userRepository,
    required super.authViewModel,
    required this.characterId,
  });

  final UserRepository _userRepository;
  final int characterId;

  @override
  Future<CharacterDetail> fetch() =>
      _userRepository.getCharacterDetail(characterId);

  @override
  CharacterDetail withFavourite(
    CharacterDetail detail, {
    required bool favourite,
  }) => detail.withFavourite(favourite: favourite);

  @override
  Future<void> saveFavourite(
    CharacterDetail detail, {
    required bool favourite,
  }) => _userRepository.setFavouriteCharacter(
    UserCharacterFavourite(
      id: detail.id,
      name: detail.name,
      imageUrl: detail.imageUrl,
      siteUrl: detail.siteUrl,
    ),
    favourite: favourite,
  );
}
