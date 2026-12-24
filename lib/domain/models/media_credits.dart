import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/person_name.dart';

/// A company behind an anime: who animated it ([isMain]) or paid for it.
class MediaStudio {
  const MediaStudio({
    required this.id,
    required this.name,
    this.isMain = false,
  });

  final int id;
  final String name;
  final bool isMain;

  /// The `studios` of a title: the main ones, then the other studios, then
  /// the companies that don't animate.
  static List<MediaStudio> listFromJson(Map<String, dynamic> json) {
    final edges = [
      for (final edge in json.objects('edges'))
        if (edge.object('node') case final node
            when node.integer('id') > 0 && node.text('name').isNotEmpty)
          (
            rank: edge.flag('isMain')
                ? 0
                : node.flag('isAnimationStudio')
                ? 1
                : 2,
            studio: MediaStudio(
              id: node.integer('id'),
              name: node.text('name'),
              isMain: edge.flag('isMain'),
            ),
          ),
    ];
    return [
      for (var rank = 0; rank <= 2; rank++)
        for (final edge in edges)
          if (edge.rank == rank) edge.studio,
    ];
  }
}

/// Who voices a character in one language.
class MediaVoice {
  const MediaVoice({
    required this.id,
    required this.name,
    required this.language,
    this.imageUrl,
  });

  final int id;
  final String name;

  /// AniList's English name of it ("Japanese").
  final String language;
  final String? imageUrl;

  static const String japanese = 'Japanese';
}

class MediaCharacter {
  const MediaCharacter({
    required this.id,
    required this.name,
    required this.role,
    this.imageUrl,
    this.voices = const [],
  });

  final int id;
  final String name;
  final String role;
  final String? imageUrl;

  /// Who voices them, the best known first in each language.
  final List<MediaVoice> voices;

  bool get isMain => role == 'MAIN';

  MediaVoice? voiceIn(String? language) =>
      voices.where((voice) => voice.language == language).firstOrNull;

  factory MediaCharacter.fromEdgeJson(Map<String, dynamic> edge) {
    final node = edge.object('node');
    return MediaCharacter(
      id: node.integer('id'),
      name: preferredName(node['name']),
      role: edge.text('role', 'SUPPORTING'),
      imageUrl: node.pictureUrl('image'),
      voices: [
        for (final voice in edge.objects('voiceActors'))
          if (voice.text('languageV2') case final language
              when language.isNotEmpty)
            MediaVoice(
              id: voice.integer('id'),
              name: preferredName(voice['name']),
              language: language,
              imageUrl: voice.pictureUrl('image'),
            ),
      ],
    );
  }

  /// The languages [characters] are voiced in, the most voiced first.
  static List<String> voiceLanguages(Iterable<MediaCharacter> characters) {
    final counts = <String, int>{};
    for (final character in characters) {
      for (final language in {for (final v in character.voices) v.language}) {
        counts[language] = (counts[language] ?? 0) + 1;
      }
    }
    // The index keeps AniList's order among equals: List.sort isn't stable.
    final order = counts.keys.toList();
    return [...order]..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0
          ? byCount
          : order.indexOf(a).compareTo(order.indexOf(b));
    });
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

  static final RegExp _authorRole = RegExp(
    r'^(Story & Art|Story|Art|Illustration|Original (Story|Creator))'
    r'( \(.*\))?$',
  );

  /// Whether they wrote or drew the manga or novel this is a credit of.
  bool get isAuthor => _authorRole.hasMatch(role);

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
