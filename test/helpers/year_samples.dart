import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// A title finished in [month] of [year], scored out of 10 (0: not scored).
MediaListEntry finished(
  int id, {
  int? month = 1,
  int year = 2026,
  double score = 0,
  MediaType type = MediaType.anime,
  int units = 12,
  int? minutes = 25,
  List<String> genres = const [],
  String? title,
  int? averageScore,
  bool isAdult = false,
  bool isPrivate = false,
  MediaListStatus status = MediaListStatus.completed,
}) => MediaListEntry(
  id: id,
  mediaId: id,
  status: status,
  score: score,
  progress: units,
  isPrivate: isPrivate,
  completedAt: FuzzyDate(year: year, month: month),
  media: Media(
    id: id,
    type: type,
    title: MediaTitle(userPreferred: title ?? 'Show $id'),
    episodes: type == MediaType.anime ? units : null,
    chapters: type == MediaType.manga ? units : null,
    duration: type == MediaType.anime ? minutes : null,
    genres: genres,
    averageScore: averageScore,
    isAdult: isAdult,
  ),
);
