import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// An upcoming episode of a title the user is watching, announced with a
/// local notification when it airs.
class EpisodeAlert {
  const EpisodeAlert({
    required this.mediaId,
    required this.episode,
    required this.airingAt,
    required this.title,
  });

  final int mediaId;
  final int episode;

  /// When the episode airs (UTC).
  final DateTime airingAt;
  final String title;

  /// Stable notification id: one per title and episode.
  int get notificationId => (mediaId * 1000 + episode) & 0x7fffffff;

  /// Parses an AniList `AiringSchedule` node; null when a field is missing.
  /// [titles] (media id → title the user sees) wins over the node's title.
  static EpisodeAlert? fromJson(
    Map<String, dynamic> json, {
    Map<int, String> titles = const {},
  }) {
    final media = json.object('media');
    final mediaId = media.integerOrNull('id');
    final episode = json.integerOrNull('episode');
    final airingAt = json.integerOrNull('airingAt');
    if (mediaId == null || episode == null || airingAt == null) return null;
    final title =
        titles[mediaId] ??
        MediaTitle.fromJson(media.object('title')).userPreferred;
    if (title.isEmpty) return null;
    return EpisodeAlert(
      mediaId: mediaId,
      episode: episode,
      airingAt: DateTime.fromMillisecondsSinceEpoch(
        airingAt * 1000,
        isUtc: true,
      ),
      title: title,
    );
  }
}
