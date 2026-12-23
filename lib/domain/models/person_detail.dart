import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/person_name.dart';
import 'package:anix/domain/utils/review_text.dart';

/// What AniList tells about a character or a person who makes titles.
sealed class PersonDetail {
  const PersonDetail({
    required this.id,
    required this.name,
    this.nativeName,
    this.imageUrl,
    this.about = const [],
    this.favourites = 0,
    this.isFavourite = false,
    this.siteUrl,
  });

  PersonDetail.fromJson(Map<String, dynamic> json)
    : id = json.integer('id'),
      name = preferredName(json['name']),
      nativeName = json.object('name').textOrNull('native')?.trim(),
      imageUrl = json.pictureUrl('image'),
      about = parseReviewHtml(json.text('description')),
      favourites = json.integer('favourites'),
      isFavourite = json.flag('isFavourite'),
      siteUrl = json.textOrNull('siteUrl');

  final int id;
  final String name;
  final String? nativeName;
  final String? imageUrl;

  /// Who they are; spoilers come marked, to stay covered.
  final List<ReviewBlock> about;
  final int favourites;

  /// Whether the viewer favourited them.
  final bool isFavourite;
  final String? siteUrl;

  /// How many favourited them once the viewer does, or no longer does.
  int _favouritesWith({required bool favourite}) {
    if (favourite == isFavourite) return favourites;
    final count = favourites + (favourite ? 1 : -1);
    return count < 0 ? 0 : count;
  }
}

class CharacterDetail extends PersonDetail {
  const CharacterDetail({
    required super.id,
    required super.name,
    super.nativeName,
    super.imageUrl,
    super.about,
    super.favourites,
    super.isFavourite,
    super.siteUrl,
    this.media = const [],
    this.voiceActors = const [],
  });

  CharacterDetail.fromJson(super.json)
    : media = [
        for (final edge in json.object('media').objects('edges'))
          Media.fromJson(edge.object('node')),
      ],
      voiceActors = _distinct([
        for (final edge in json.object('media').objects('edges'))
          for (final actor in edge.objects('voiceActors'))
            UserStaffFavourite.fromJson(actor),
      ], (actor) => actor.id),
      super.fromJson();

  /// The best known titles they are in.
  final List<Media> media;

  /// Who voices them in those titles, in Japanese.
  final List<UserStaffFavourite> voiceActors;

  CharacterDetail withFavourite({required bool favourite}) => CharacterDetail(
    id: id,
    name: name,
    nativeName: nativeName,
    imageUrl: imageUrl,
    about: about,
    favourites: _favouritesWith(favourite: favourite),
    isFavourite: favourite,
    siteUrl: siteUrl,
    media: media,
    voiceActors: voiceActors,
  );
}

/// Someone's voice in a title.
class StaffRole {
  const StaffRole({required this.character, required this.media});

  final UserCharacterFavourite character;
  final Media media;
}

/// A title someone worked on, and as what.
class StaffWork {
  const StaffWork({required this.media, required this.roles});

  final Media media;

  /// As AniList writes them, such as "Director".
  final List<String> roles;
}

/// A voice actor, director, author…
class StaffDetail extends PersonDetail {
  const StaffDetail({
    required super.id,
    required super.name,
    super.nativeName,
    super.imageUrl,
    super.about,
    super.favourites,
    super.isFavourite,
    super.siteUrl,
    this.occupations = const [],
    this.roles = const [],
    this.works = const [],
  });

  StaffDetail.fromJson(super.json)
    : occupations = [
        for (final occupation in json.texts('primaryOccupations'))
          if (occupation.isNotEmpty) occupation,
      ],
      roles = _roles(json.object('characterMedia').objects('edges')),
      works = _works(json.object('staffMedia').objects('edges')),
      super.fromJson();

  /// As AniList writes them, such as "Voice Actor".
  final List<String> occupations;

  /// Each character once, in the best known title; main ones first.
  final List<StaffRole> roles;
  final List<StaffWork> works;

  /// Whether [roles] say more about them than [works].
  bool get isVoiceActor => occupations.contains('Voice Actor') || works.isEmpty;

  static List<StaffRole> _roles(Iterable<Map<String, dynamic>> edges) {
    List<StaffRole> read({required bool main}) => [
      for (final edge in edges)
        if ((edge.text('characterRole') == 'MAIN') == main)
          for (final character in edge.objects('characters'))
            StaffRole(
              character: UserCharacterFavourite.fromJson(character),
              media: Media.fromJson(edge.object('node')),
            ),
    ];
    return _distinct([
      ...read(main: true),
      ...read(main: false),
    ], (role) => role.character.id);
  }

  /// AniList has one item per job: a title comes once, with all of them.
  static List<StaffWork> _works(Iterable<Map<String, dynamic>> edges) {
    final works = <int, StaffWork>{};
    for (final edge in edges) {
      final media = Media.fromJson(edge.object('node'));
      if (media.id <= 0) continue;
      final work = works.putIfAbsent(
        media.id,
        () => StaffWork(media: media, roles: []),
      );
      final role = edge.text('staffRole').trim();
      if (role.isNotEmpty && !work.roles.contains(role)) work.roles.add(role);
    }
    return works.values.toList();
  }

  StaffDetail withFavourite({required bool favourite}) => StaffDetail(
    id: id,
    name: name,
    nativeName: nativeName,
    imageUrl: imageUrl,
    about: about,
    favourites: _favouritesWith(favourite: favourite),
    isFavourite: favourite,
    siteUrl: siteUrl,
    occupations: occupations,
    roles: roles,
    works: works,
  );
}

/// [items] without those AniList gave no id, nor the repeated ones.
List<T> _distinct<T>(List<T> items, int Function(T item) idOf) {
  final seen = <int>{};
  return [
    for (final item in items)
      if (idOf(item) > 0 && seen.add(idOf(item))) item,
  ];
}
