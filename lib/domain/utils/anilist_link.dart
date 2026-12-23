import 'package:anix/domain/models/media.dart';

enum AniListLinkKind { media, character, staff, user, thread, activity }

/// A page of AniList's site the app has a screen for.
class AniListLink {
  const AniListLink(
    this.kind, {
    this.id = 0,
    this.name = '',
    this.mediaType = MediaType.anime,
    this.commentId,
  });

  final AniListLinkKind kind;

  /// 0 for a user: their address has the name.
  final int id;

  /// As the address spells it, to show until the real one arrives.
  final String name;

  /// Of a [AniListLinkKind.media].
  final MediaType mediaType;

  /// The comment of a thread it points to.
  final int? commentId;

  /// Null for other sites, and pages the app doesn't have.
  static AniListLink? tryParse(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !const {'anilist.co', 'www.anilist.co'}.contains(uri.host)) {
      return null;
    }
    final List<String> parts;
    try {
      parts = [...uri.pathSegments.where((part) => part.isNotEmpty)];
    } on FormatException {
      return null;
    }
    if (parts.length < 2) return null;
    if (parts.first == 'forum') {
      final id = parts.length > 2 && parts[1] == 'thread'
          ? _id(parts[2])
          : null;
      return id == null
          ? null
          : AniListLink(
              AniListLinkKind.thread,
              id: id,
              commentId: parts.length > 4 && parts[3] == 'comment'
                  ? _id(parts[4])
                  : null,
            );
    }
    if (parts.first == 'user') {
      // Its lists and stats are pages of their own; a number is an old id.
      return parts.length > 2 || _id(parts[1]) != null
          ? null
          : AniListLink(AniListLinkKind.user, name: parts[1]);
    }
    final kind = switch (parts.first) {
      'anime' || 'manga' => AniListLinkKind.media,
      'character' => AniListLinkKind.character,
      'staff' => AniListLinkKind.staff,
      'activity' => AniListLinkKind.activity,
      _ => null,
    };
    final id = _id(parts[1]);
    if (kind == null || id == null) return null;
    return AniListLink(
      kind,
      id: id,
      name: parts.length > 2 ? parts[2].replaceAll('-', ' ') : '',
      mediaType: parts.first == 'manga' ? MediaType.manga : MediaType.anime,
    );
  }

  static int? _id(String text) {
    final id = int.tryParse(text);
    return id == null || id <= 0 ? null : id;
  }
}
