import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';

Media seriesMedia(
  int id,
  String title, {
  int? year,
  String format = 'TV',
  String status = 'FINISHED',
  int episodes = 12,
  int? average,
}) => Media(
  id: id,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: title),
  format: format,
  status: status,
  episodes: episodes,
  startYear: year,
  averageScore: average,
);

MediaListEntry seriesEntry(
  Media media, {
  double score = 0,
  MediaListStatus status = MediaListStatus.completed,
  int finishedMonth = 1,
  int updated = 0,
}) => MediaListEntry(
  id: media.id + 5000,
  mediaId: media.id,
  status: status,
  score: score,
  progress: media.episodes ?? 0,
  completedAt: FuzzyDate(year: 2026, month: finishedMonth, day: 1),
  updatedAt: updated,
  media: media,
);

final apothecary = [
  seriesMedia(1, 'The Apothecary Diaries', year: 2023, episodes: 24),
  seriesMedia(2, 'The Apothecary Diaries Season 2', year: 2025, episodes: 24),
  seriesMedia(3, 'The Apothecary Diaries Season 3', year: 2026),
];
final apothecaryFilm = seriesMedia(
  4,
  'The Apothecary Diaries Movie',
  year: 2027,
  format: 'MOVIE',
  episodes: 1,
);

/// Three seasons completed, a film that isn't on the list, and one title of
/// its own ("Cowboy Bebop").
List<MediaListEntry> apothecaryList() => [
  seriesEntry(apothecary[2], score: 8.5, finishedMonth: 12),
  seriesEntry(apothecary[1], score: 9.5, finishedMonth: 11),
  seriesEntry(seriesMedia(9, 'Cowboy Bebop', year: 1998), score: 9.2),
  seriesEntry(apothecary[0], score: 9, finishedMonth: 10),
];

SeriesLinks apothecaryLinks() => SeriesLinks(
  pairs: const [(1, 2), (2, 1), (2, 3), (3, 4)],
  asked: const {1, 2, 3, 9},
  linked: {
    for (final media in [...apothecary, apothecaryFilm]) media.id: media,
  },
  related: {
    1: [
      MediaRelation(
        relationType: 'SPIN_OFF',
        media: seriesMedia(30, 'Junior High', year: 2024),
      ),
    ],
  },
);
