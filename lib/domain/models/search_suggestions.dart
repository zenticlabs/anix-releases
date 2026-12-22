import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// A character matching a search, with the title they're best known from.
class CharacterSuggestion {
  const CharacterSuggestion({
    required this.character,
    this.knownFrom,
    this.isAdult = false,
  });

  final UserCharacterFavourite character;

  /// Their most popular title, to tell namesakes apart.
  final String? knownFrom;

  /// Whether that title is an adult one.
  final bool isAdult;

  factory CharacterSuggestion.fromJson(Map<String, dynamic> json) {
    final media = json.object('media').objects('nodes').firstOrNull ?? const {};
    final title = media.object('title').text('userPreferred').trim();
    return CharacterSuggestion(
      character: UserCharacterFavourite.fromJson(json),
      knownFrom: title.isEmpty ? null : title,
      isAdult: media.flag('isAdult'),
    );
  }
}

/// What the search field suggests while typing: titles, then characters.
class SearchSuggestions {
  const SearchSuggestions({this.media = const [], this.characters = const []});

  static const empty = SearchSuggestions();

  final List<Media> media;
  final List<CharacterSuggestion> characters;

  bool get isEmpty => media.isEmpty && characters.isEmpty;
}
