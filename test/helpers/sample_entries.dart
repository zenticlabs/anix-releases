import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

MediaListEntry statsEntry({
  required int id,
  required String title,
  required MediaListStatus status,
  required double score,
  int? averageScore = 70,
  String? source = 'MANGA',
  List<String> genres = const ['Action'],
}) {
  return MediaListEntry(
    id: id,
    mediaId: id + 1000,
    status: status,
    score: score,
    progress: 12,
    media: Media(
      id: id + 1000,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: title),
      source: source,
      averageScore: averageScore,
      genres: genres,
      episodes: 12,
    ),
  );
}

MediaListEntry sampleEntry({
  int id = 101,
  MediaType type = MediaType.anime,
  MediaListStatus status = MediaListStatus.current,
  double score = 8.5,
  int progress = 4,
  int? episodes = 13,
  int? chapters,
  String mediaStatus = 'FINISHED',
  int? averageScore = 90,
  List<String> genres = const ['Action', 'Adventure', 'Mystery'],
}) {
  return MediaListEntry(
    id: id,
    mediaId: 500 + id,
    status: status,
    score: score,
    progress: progress,
    media: Media(
      id: 500 + id,
      type: type,
      title: const MediaTitle(userPreferred: 'Frieren: Beyond Journey\'s End'),
      format: type == MediaType.anime ? 'TV' : 'MANGA',
      status: mediaStatus,
      episodes: episodes,
      chapters: chapters,
      seasonYear: 2023,
      averageScore: averageScore,
      genres: genres,
    ),
  );
}
