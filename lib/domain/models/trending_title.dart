import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// A trending title with the pictures of its leading characters.
class TrendingTitle {
  const TrendingTitle({required this.media, this.faces = const []});

  final Media media;

  /// Pictures of its characters, the main ones first.
  final List<String> faces;

  factory TrendingTitle.fromJson(Map<String, dynamic> json) => TrendingTitle(
    media: Media.fromJson(json),
    faces: [
      for (final character in json.object('characters').objects('nodes'))
        // AniList serves a "no picture" drawing for who has none.
        if (character.pictureUrl('image') case final url?
            when !url.endsWith('/default.jpg'))
          url,
    ],
  );
}
