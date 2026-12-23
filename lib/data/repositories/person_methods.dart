import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/activity_methods.dart';
import 'package:anix/data/repositories/favourite_edits.dart';
import 'package:anix/data/services/queries/person_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/domain/models/social_change.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// The part of `UserRepository` about characters and the people who make
/// titles.
mixin PersonMethods on ActivityMethods {
  late final FavouriteEdits _favouriteEdits = FavouriteEdits(graphql);

  Future<CharacterDetail> getCharacterDetail(int characterId) async =>
      CharacterDetail.fromJson(
        await _detail(
          PersonQueries.characterDetailQuery,
          'Character',
          characterId,
          missing: AniListErrorCode.characterNotFound,
        ),
      );

  Future<StaffDetail> getStaffDetail(int staffId) async => StaffDetail.fromJson(
    await _detail(
      PersonQueries.staffDetailQuery,
      'Staff',
      staffId,
      missing: AniListErrorCode.staffNotFound,
    ),
  );

  Future<Map<String, dynamic>> _detail(
    String document,
    String field,
    int id, {
    required AniListErrorCode missing,
  }) async {
    final data = await graphql.query(
      document,
      variables: {'id': id},
      cacheTtl: const Duration(minutes: 10),
      publicData: true,
    );
    final json = accountOptions.visible(data).objectOrNull(field);
    if (json == null) throw AniListException(missing);
    return _favouriteEdits.applyTo(json, field, id);
  }

  /// Makes [character] one of the viewer's favourites, or no longer one.
  Future<void> setFavouriteCharacter(
    UserCharacterFavourite character, {
    required bool favourite,
  }) async {
    await _setFavourite(
      'Character',
      character.id,
      favourite: favourite,
      stateQuery: PersonQueries.isFavouriteCharacterQuery,
      detailQuery: PersonQueries.characterDetailQuery,
      idVariable: 'characterId',
      missing: AniListErrorCode.characterNotFound,
    );
    announce(CharacterFavouriteChanged(character, isFavourite: favourite));
  }

  /// Makes [staff] one of the viewer's favourites, or no longer one.
  Future<void> setFavouriteStaff(
    UserStaffFavourite staff, {
    required bool favourite,
  }) async {
    await _setFavourite(
      'Staff',
      staff.id,
      favourite: favourite,
      stateQuery: PersonQueries.isFavouriteStaffQuery,
      detailQuery: PersonQueries.staffDetailQuery,
      idVariable: 'staffId',
      missing: AniListErrorCode.staffNotFound,
    );
    announce(StaffFavouriteChanged(staff, isFavourite: favourite));
  }

  /// AniList can only toggle, so this asks how it stands first, as
  /// `MediaRepository.setFavourite` does.
  Future<void> _setFavourite(
    String field,
    int id, {
    required bool favourite,
    required String stateQuery,
    required String detailQuery,
    required String idVariable,
    required AniListErrorCode missing,
  }) async {
    final variables = {'id': id};
    var isFavourite = _favouriteEdits.justSet(field, id);
    if (isFavourite == null) {
      final current = await graphql.query(stateQuery, variables: variables);
      final json = current.objectOrNull(field);
      if (json == null) throw AniListException(missing);
      isFavourite = json.flag('isFavourite');
    }
    if (isFavourite != favourite) {
      await graphql.query(
        PersonQueries.toggleFavouriteMutation,
        variables: {idVariable: id},
      );
    }
    _favouriteEdits.add(field, id, favourite: favourite);
    graphql
      ..invalidateCache()
      ..dropCached(detailQuery, variables: variables);
  }
}
