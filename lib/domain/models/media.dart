import 'package:anix/domain/models/media_link.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/domain/utils/anilist_text_cleaner.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/person_name.dart';

/// Media type in AniList (`ANIME` or `MANGA`).
enum MediaType {
  anime('ANIME'),
  manga('MANGA');

  const MediaType(this.apiValue);
  final String apiValue;

  static MediaType fromApi(String? value) {
    return value == 'MANGA' ? MediaType.manga : MediaType.anime;
  }
}

/// AniList release season.
enum MediaSeason {
  winter('WINTER'),
  spring('SPRING'),
  summer('SUMMER'),
  fall('FALL');

  const MediaSeason(this.apiValue);
  final String apiValue;

  static MediaSeason fromMonth(int month) {
    if (month <= 3) return MediaSeason.winter;
    if (month <= 6) return MediaSeason.spring;
    if (month <= 9) return MediaSeason.summer;
    return MediaSeason.fall;
  }

  static MediaSeason? fromApi(String? value) {
    for (final s in MediaSeason.values) {
      if (s.apiValue == value) return s;
    }
    return null;
  }
}

class MediaTitle {
  const MediaTitle({
    required this.userPreferred,
    this.romaji,
    this.english,
    this.nativeTitle,
  });

  final String userPreferred;
  final String? romaji;
  final String? english;
  final String? nativeTitle;

  /// Whether any spelling people type has [query], in lower case.
  bool matches(String query) =>
      userPreferred.toLowerCase().contains(query) ||
      (romaji?.toLowerCase().contains(query) ?? false) ||
      (english?.toLowerCase().contains(query) ?? false);

  factory MediaTitle.fromJson(Map<String, dynamic> json) {
    String? named(String key) {
      final value = json.text(key).trim();
      return value.isEmpty ? null : value;
    }

    final romaji = named('romaji');
    final english = named('english');
    final nativeTitle = named('native');
    final preferred =
        named('userPreferred') ?? english ?? romaji ?? nativeTitle ?? '';
    return MediaTitle(
      userPreferred: preferred,
      romaji: romaji,
      english: english,
      nativeTitle: nativeTitle,
    );
  }
}

class AiringEpisode {
  const AiringEpisode({required this.episode, required this.airingAt});

  final int episode;
  final int airingAt;

  DateTime get airingDateTime => DateTime.fromMillisecondsSinceEpoch(
    airingAt * 1000,
    isUtc: true,
  ).toLocal();

  /// Time left until it airs ("2d 5h"), or null once it has aired.
  String? get formattedCountdown {
    final seconds = airingDateTime.difference(DateTime.now()).inSeconds;
    if (seconds <= 0) return null;
    final days = seconds ~/ 86400;
    final hours = (seconds % 86400) ~/ 3600;
    final mins = (seconds % 3600) ~/ 60;
    if (days > 0) return '${days}d ${hours}h';
    if (hours > 0) return '${hours}h ${mins}m';
    if (mins == 0) return '< 1m';
    return '${mins}m';
  }

  factory AiringEpisode.fromJson(Map<String, dynamic> json) => AiringEpisode(
    episode: json.integer('episode', 1),
    airingAt: json.integer('airingAt'),
  );
}

class MediaTrailer {
  const MediaTrailer({required this.id, required this.site});

  final String id;
  final String site;

  String? get launchUrl {
    final encodedId = Uri.encodeComponent(id);
    if (site.toLowerCase() == 'youtube') {
      return 'https://www.youtube.com/watch?v=$encodedId';
    }
    if (site.toLowerCase() == 'dailymotion') {
      return 'https://www.dailymotion.com/video/$encodedId';
    }
    return null;
  }

  factory MediaTrailer.fromJson(Map<String, dynamic> json) {
    return MediaTrailer(id: json.text('id'), site: json.text('site'));
  }
}

class MediaCharacter {
  const MediaCharacter({
    required this.id,
    required this.name,
    required this.role,
    this.imageUrl,
    this.voiceActorName,
  });

  final int id;
  final String name;
  final String role;
  final String? imageUrl;
  final String? voiceActorName;

  factory MediaCharacter.fromEdgeJson(Map<String, dynamic> edge) {
    final node = edge.object('node');
    final voiceActor = edge.objects('voiceActors').firstOrNull;
    return MediaCharacter(
      id: node.integer('id'),
      name: preferredName(node['name']),
      role: edge.text('role', 'SUPPORTING'),
      imageUrl: node.pictureUrl('image'),
      voiceActorName: voiceActor == null
          ? null
          : preferredName(voiceActor['name']),
    );
  }
}

class MediaStaffMember {
  const MediaStaffMember({
    required this.id,
    required this.name,
    required this.role,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String role;
  final String? imageUrl;

  factory MediaStaffMember.fromEdgeJson(Map<String, dynamic> edge) {
    final node = edge.object('node');
    return MediaStaffMember(
      id: node.integer('id'),
      name: preferredName(node['name']),
      role: edge.text('role'),
      imageUrl: node.pictureUrl('image'),
    );
  }
}

class MediaRelation {
  const MediaRelation({required this.relationType, required this.media});

  final String relationType;
  final Media media;

  factory MediaRelation.fromEdgeJson(Map<String, dynamic> edge) =>
      MediaRelation(
        relationType: edge.text('relationType', 'OTHER'),
        media: Media.fromJson(edge.object('node')),
      );

  /// What matters most first; a type not listed comes last.
  static const _order = [
    'SOURCE',
    'SEQUEL',
    'PREQUEL',
    'PARENT',
    'ADAPTATION',
    'ALTERNATIVE',
    'SPIN_OFF',
    'SIDE_STORY',
    'SUMMARY',
    'COMPILATION',
    'CONTAINS',
    'OTHER',
    'CHARACTER',
  ];

  /// AniList gives them in no useful order: One Piece's manga came after 30
  /// specials. The original work and the next parts go first and, among those
  /// of one type, the ones that share the [title] (the manga of an anime).
  static List<MediaRelation> sorted(
    List<MediaRelation> relations,
    MediaTitle title,
  ) {
    final name = title.userPreferred.toLowerCase();
    int rank(MediaRelation relation) {
      final type = _order.indexOf(relation.relationType);
      final namesake = relation.media.title.userPreferred.toLowerCase() == name;
      return (type < 0 ? _order.length : type) * 2 + (namesake ? 0 : 1);
    }

    // The index keeps AniList's order among equals: List.sort isn't stable.
    final indexed = relations.indexed.toList()
      ..sort((a, b) {
        final byRank = rank(a.$2).compareTo(rank(b.$2));
        return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
      });
    return [for (final (_, relation) in indexed) relation];
  }
}

class Media {
  const Media({
    required this.id,
    required this.type,
    required this.title,
    this.format,
    this.source,
    this.status,
    this.description,
    this.episodes,
    this.chapters,
    this.volumes,
    this.duration,
    this.season,
    this.seasonYear,
    this.startYear,
    this.startMonth,
    this.startDay,
    this.averageScore,
    this.genres = const [],
    this.isAdult = false,
    this.coverLarge,
    this.coverExtraLarge,
    this.coverColorHex,
    this.bannerImage,
    this.nextAiringEpisode,
    this.studios = const [],
    this.trailer,
    this.characters = const [],
    this.staff = const [],
    this.relations = const [],
    this.recommendations = const [],
    this.reviews = const [],
    this.hasMoreReviews = false,
    this.siteUrl,
    this.streamingLinks = const [],
    this.isFavourite,
    this.tags = const [],
    this.standing = const MediaStanding(),
  });

  final int id;
  final MediaType type;
  final MediaTitle title;
  final String? format;
  final String? source;
  final String? status;
  final String? description;
  final int? episodes;
  final int? chapters;
  final int? volumes;
  final int? duration;
  final MediaSeason? season;
  final int? seasonYear;
  final int? startYear;

  /// Month and day of the start date, when AniList knows them.
  final int? startMonth;
  final int? startDay;
  final int? averageScore;
  final List<String> genres;

  /// Whether AniList marks it 18+ (ecchi isn't).
  final bool isAdult;
  final String? coverLarge;
  final String? coverExtraLarge;
  final String? coverColorHex;
  final String? bannerImage;
  final AiringEpisode? nextAiringEpisode;
  final List<String> studios;
  final MediaTrailer? trailer;
  final List<MediaCharacter> characters;
  final List<MediaStaffMember> staff;
  final List<MediaRelation> relations;
  final List<Media> recommendations;

  /// The best liked reviews; only the details have them.
  final List<MediaReview> reviews;
  final bool hasMoreReviews;
  final String? siteUrl;

  /// Where to watch or read it officially; only the details have them.
  final List<MediaLink> streamingLinks;

  /// Whether the viewer favourited it; null when it wasn't asked.
  final bool? isFavourite;

  /// Themes and tropes, the most fitting first; only the details have them.
  final List<MediaTag> tags;

  /// How it does among AniList's users; only the details have it.
  final MediaStanding standing;

  int? get totalUnits => type == MediaType.anime ? episodes : chapters;

  /// Episodes out so far, known only while a next one is scheduled.
  int? get airedEpisodes {
    final next = nextAiringEpisode;
    return next == null ? null : next.episode - 1;
  }

  bool get isReleased => status != 'NOT_YET_RELEASED';

  bool get isReleasing => status == 'RELEASING';

  int? get releaseYear => seasonYear ?? startYear;

  String? get bestCover => coverExtraLarge ?? coverLarge;

  /// Synopsis without AniList markup; empty when there is none.
  String get cleanDescription {
    final raw = description;
    if (raw == null || raw.trim().isEmpty) return '';
    return cleanAniListMarkup(raw);
  }

  factory Media.fromJson(Map<String, dynamic> json) {
    final startDate = json.object('startDate');
    final cover = json.object('coverImage');
    final nextEpisode = json.objectOrNull('nextAiringEpisode');
    final trailer = json.object('trailer');
    return Media(
      id: json.integer('id'),
      type: MediaType.fromApi(json.textOrNull('type')),
      title: MediaTitle.fromJson(json.object('title')),
      format: json.textOrNull('format'),
      source: json.textOrNull('source'),
      status: json.textOrNull('status'),
      description: json.textOrNull('description'),
      episodes: json.integerOrNull('episodes'),
      chapters: json.integerOrNull('chapters'),
      volumes: json.integerOrNull('volumes'),
      duration: json.integerOrNull('duration'),
      season: MediaSeason.fromApi(json.textOrNull('season')),
      seasonYear: json.integerOrNull('seasonYear'),
      startYear: startDate.integerOrNull('year'),
      startMonth: startDate.integerOrNull('month'),
      startDay: startDate.integerOrNull('day'),
      averageScore: json.integerOrNull('averageScore'),
      genres: json.texts('genres'),
      isAdult: json.flag('isAdult'),
      coverLarge: cover.textOrNull('large'),
      coverExtraLarge: cover.textOrNull('extraLarge'),
      coverColorHex: cover.textOrNull('color'),
      bannerImage: json.textOrNull('bannerImage'),
      nextAiringEpisode: nextEpisode == null
          ? null
          : AiringEpisode.fromJson(nextEpisode),
      studios: [
        for (final studio in json.object('studios').objects('nodes'))
          ?studio.textOrNull('name'),
      ],
      trailer: trailer.text('id').isEmpty
          ? null
          : MediaTrailer.fromJson(trailer),
      characters: json
          .object('characters')
          .objects('edges')
          .map(MediaCharacter.fromEdgeJson)
          .toList(),
      staff: json
          .object('staff')
          .objects('edges')
          .map(MediaStaffMember.fromEdgeJson)
          .toList(),
      relations: json
          .object('relations')
          .objects('edges')
          .map(MediaRelation.fromEdgeJson)
          .where((relation) => relation.media.id > 0)
          .toList(),
      recommendations: json
          .object('recommendations')
          .objects('nodes')
          .map((node) => Media.fromJson(node.object('mediaRecommendation')))
          .where((media) => media.id > 0)
          .toList(),
      reviews: [
        for (final review in json.object('reviews').objects('nodes'))
          ?MediaReview.tryParse(review),
      ],
      hasMoreReviews: json
          .object('reviews')
          .object('pageInfo')
          .flag('hasNextPage'),
      siteUrl: json.textOrNull('siteUrl'),
      streamingLinks: MediaLink.streamingFromJson(
        json.objects('externalLinks'),
      ),
      isFavourite: json.containsKey('isFavourite')
          ? json.flag('isFavourite')
          : null,
      tags: MediaTag.listFromJson(json.objects('tags')),
      standing: MediaStanding.fromJson(json),
    );
  }
}

class AiringScheduleItem {
  const AiringScheduleItem({required this.episodeInfo, required this.media});

  final AiringEpisode episodeInfo;
  final Media media;

  factory AiringScheduleItem.fromJson(Map<String, dynamic> json) =>
      AiringScheduleItem(
        episodeInfo: AiringEpisode.fromJson(json),
        media: Media.fromJson(json.object('media')),
      );
}
