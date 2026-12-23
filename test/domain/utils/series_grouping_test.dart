import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/series_grouping.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/series_samples.dart';

void main() {
  test('joins the completed seasons in order, with what is missing', () {
    final groups = SeriesGrouping.group(apothecaryList(), apothecaryLinks());
    expect(groups.keys, unorderedEquals([1, 2, 3]));
    final group = groups[2]!;
    expect(group.parts.map((p) => p.media.id), [1, 2, 3, 4]);
    expect(group.completed.map((p) => p.number?.season), [1, 2, 3]);
    expect(group.seasonCount, 3);
    expect(group.episodes, 60);
    expect(group.score, 9);
    expect(group.favorite?.media.id, 2);
    expect(group.lastFinished.mediaId, 3);
    expect(group.unfinished, (count: 3, total: 4, inSeasons: false));
    expect(group.title.userPreferred, 'The Apothecary Diaries');
  });

  test('joins two seasons through one that is not on the list', () {
    final groups = SeriesGrouping.group(
      [seriesEntry(apothecary[0]), seriesEntry(apothecary[2])],
      SeriesLinks(
        pairs: const [(1, 2), (3, 2)],
        asked: const {1, 3},
        linked: {2: apothecary[1]},
      ),
    );
    expect(groups[1]!.completed.length, 2);
    expect(groups[1]!.parts[1].entry, isNull);
  });

  test('a single completed title is no group', () {
    final groups = SeriesGrouping.group([
      seriesEntry(apothecary[0]),
      seriesEntry(apothecary[1], status: MediaListStatus.planning),
    ], apothecaryLinks());
    expect(groups, isEmpty);
  });

  test('titles with their own names are not counted as seasons', () {
    final first = seriesMedia(1, 'Dragon Ball', year: 1986);
    final second = seriesMedia(2, 'Dragon Ball Z', year: 1989);
    final group = SeriesGrouping.group([
      seriesEntry(second, score: 9),
      seriesEntry(first, score: 9),
    ], const SeriesLinks(pairs: [(1, 2)], asked: {1, 2}))[1]!;
    expect(group.seasonCount, isNull);
    // A tie has no favorite.
    expect(group.favorite, isNull);
  });

  test('unscored seasons stay out of the mean', () {
    final group = SeriesGrouping.group([
      seriesEntry(apothecary[0], score: 8),
      seriesEntry(apothecary[1]),
    ], apothecaryLinks())[1]!;
    expect(group.score, 8);
    expect(group.favorite, isNull);
  });

  test('side stories stay out of the count, once each and by date', () {
    final junior = seriesMedia(20, 'Junior High', year: 2024);
    final chibi = seriesMedia(21, 'Mini Stories', year: 2023);
    final links = apothecaryLinks();
    final group = SeriesGrouping.group(
      apothecaryList(),
      SeriesLinks(
        pairs: links.pairs,
        asked: links.asked,
        linked: links.linked,
        related: {
          1: [
            MediaRelation(relationType: 'SPIN_OFF', media: junior),
            MediaRelation(relationType: 'SIDE_STORY', media: chibi),
          ],
          2: [
            MediaRelation(relationType: 'SIDE_STORY', media: junior),
            // Already one of the seasons.
            MediaRelation(relationType: 'ALTERNATIVE', media: apothecary[2]),
          ],
        },
      ),
    )[1]!;
    expect(group.extras.map((p) => p.media.id), [21, 20]);
    expect(group.extras.last.relation?.relationType, 'SPIN_OFF');
    expect(group.parts, hasLength(4));
    expect(group.episodes, 60);
  });
}
