import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'DuoComparison computes shared, unique lists and cross-scale scores',
    () {
      const me = UserProfile(id: 1, name: 'Eu');
      const friend = UserProfile(id: 2, name: 'Amigo');
      const m1 = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        episodes: 28,
      );
      const m2 = Media(
        id: 2,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Dandadan'),
        episodes: 12,
      );
      const m3 = Media(
        id: 3,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Vinland Saga'),
        episodes: 24,
      );

      final comp = DuoComparison.compute(
        me: me,
        friend: friend,
        myEntries: const [
          MediaListEntry(
            id: 10,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 9.5,
            progress: 28,
            media: m1,
          ),
          MediaListEntry(
            id: 11,
            mediaId: 2,
            status: MediaListStatus.current,
            score: 8.5,
            progress: 6,
            media: m2,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 20,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 9.0,
            progress: 28,
            media: m1,
          ),
          MediaListEntry(
            id: 21,
            mediaId: 3,
            status: MediaListStatus.current,
            score: 9.0,
            progress: 12,
            media: m3,
          ),
        ],
      );

      expect(comp.shared.length, 1);
      expect(comp.shared.first.media.id, 1);
      expect(comp.onlyMe.length, 1);
      expect(comp.onlyFriend.length, 1);
      expect(comp.compatibilityPercent, inInclusiveRange(50, 99));

      const user100 = UserProfile(
        id: 3,
        name: 'U100',
        scoreFormat: 'POINT_100',
      );
      const user10 = UserProfile(id: 4, name: 'U10');
      final normalizedComp = DuoComparison.compute(
        me: user100,
        friend: user10,
        myEntries: const [
          MediaListEntry(
            id: 1,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 85,
            progress: 28,
            media: m1,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 2,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 8.5,
            progress: 28,
            media: m1,
          ),
        ],
      );
      expect(normalizedComp.compatibilityPercent, 100);
    },
  );

  test(
    'DuoComparison computes normalized differences, common genres and shared watching',
    () {
      const me = UserProfile(id: 1, name: 'Me', scoreFormat: 'POINT_100');
      const friend = UserProfile(id: 2, name: 'Friend');

      const sharedWatchingMedia = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Frieren'),
        genres: ['Fantasy', 'Adventure'],
        episodes: 28,
      );
      const sharedDoneMedia = Media(
        id: 2,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Gintama'),
        genres: ['Comedy', 'Action'],
        episodes: 201,
      );

      final comp = DuoComparison.compute(
        me: me,
        friend: friend,
        myEntries: const [
          MediaListEntry(
            id: 10,
            mediaId: 1,
            status: MediaListStatus.repeating,
            score: 90,
            progress: 12,
            media: sharedWatchingMedia,
          ),
          MediaListEntry(
            id: 11,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 95,
            progress: 201,
            media: sharedDoneMedia,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 20,
            mediaId: 1,
            status: MediaListStatus.current,
            score: 9.0,
            progress: 10,
            media: sharedWatchingMedia,
          ),
          MediaListEntry(
            id: 21,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 7.0,
            progress: 201,
            media: sharedDoneMedia,
          ),
        ],
      );

      expect(comp.sharedWatchingCount, 1);
      expect(
        comp.commonGenres,
        containsAll(['Fantasy', 'Adventure', 'Comedy']),
      );
      expect(comp.commonGenres.length, lessThanOrEqualTo(3));
      final frierenItem = comp.shared.firstWhere((s) => s.media.id == 1);
      final gintamaItem = comp.shared.firstWhere((s) => s.media.id == 2);
      expect(frierenItem.bothWatching, isTrue);
      expect(
        frierenItem.normalizedScoreDifference(
          me.scoreFormat,
          friend.scoreFormat,
        ),
        0.0,
      );
      expect(gintamaItem.bothCompleted, isTrue);
      expect(
        gintamaItem.normalizedScoreDifference(
          me.scoreFormat,
          friend.scoreFormat,
        ),
        25.0,
      );
    },
  );

  test(
    'Affinity v2 handles score bias, genre cosine, planning exclusion and clashes',
    () {
      const me = UserProfile(
        id: 1,
        name: 'StrictUser',
        scoreFormat: 'POINT_10',
        favouriteAnimeIds: {1, 2},
        animeStats: MediaStatsSummary(
          genres: [
            GenreStat(
              genre: 'Action',
              count: 30,
              meanScore: 80,
              minutesWatched: 600,
            ),
            GenreStat(
              genre: 'Sci-Fi',
              count: 20,
              meanScore: 85,
              minutesWatched: 400,
            ),
          ],
        ),
      );
      const friend = UserProfile(
        id: 2,
        name: 'LenientUser',
        scoreFormat: 'POINT_10',
        favouriteAnimeIds: {1, 3},
        animeStats: MediaStatsSummary(
          genres: [
            GenreStat(
              genre: 'Action',
              count: 25,
              meanScore: 88,
              minutesWatched: 500,
            ),
            GenreStat(
              genre: 'Sci-Fi',
              count: 18,
              meanScore: 90,
              minutesWatched: 360,
            ),
          ],
        ),
      );

      const a1 = Media(
        id: 1,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'A1'),
      );
      const a2 = Media(
        id: 2,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'A2'),
      );
      const a3 = Media(
        id: 3,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'A3'),
      );
      const a4 = Media(
        id: 4,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'A4'),
      );
      const p1 = Media(
        id: 99,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Plan'),
      );

      final alignedWithBias = DuoComparison.compute(
        me: me,
        friend: friend,
        myEntries: const [
          MediaListEntry(
            id: 1,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 6,
            progress: 12,
            media: a1,
          ),
          MediaListEntry(
            id: 2,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 7,
            progress: 12,
            media: a2,
          ),
          MediaListEntry(
            id: 3,
            mediaId: 3,
            status: MediaListStatus.completed,
            score: 8,
            progress: 12,
            media: a3,
          ),
          MediaListEntry(
            id: 4,
            mediaId: 99,
            status: MediaListStatus.planning,
            score: 0,
            progress: 0,
            media: p1,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 11,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 8,
            progress: 12,
            media: a1,
          ),
          MediaListEntry(
            id: 12,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 9,
            progress: 12,
            media: a2,
          ),
          MediaListEntry(
            id: 13,
            mediaId: 3,
            status: MediaListStatus.completed,
            score: 10,
            progress: 12,
            media: a3,
          ),
        ],
      );

      final bdAligned = alignedWithBias.affinityBreakdown!;
      expect(bdAligned.relativeAlignmentPercent, 100);
      expect(bdAligned.directAgreementPercent, 80);
      expect(bdAligned.genreSimilarityPercent, greaterThan(95));
      expect(bdAligned.catalogOverlapPercent, 100); // planning excluded!
      expect(bdAligned.sharedFavCount, 1);
      expect(bdAligned.statusClashCount, 0);

      final withClashAndInverted = DuoComparison.compute(
        me: me,
        friend: friend,
        myEntries: const [
          MediaListEntry(
            id: 1,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 9,
            progress: 12,
            media: a1,
          ),
          MediaListEntry(
            id: 2,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 7,
            progress: 12,
            media: a2,
          ),
          MediaListEntry(
            id: 3,
            mediaId: 3,
            status: MediaListStatus.completed,
            score: 5,
            progress: 12,
            media: a3,
          ),
          MediaListEntry(
            id: 4,
            mediaId: 4,
            status: MediaListStatus.completed,
            score: 9,
            progress: 12,
            media: a4,
          ),
        ],
        friendEntries: const [
          MediaListEntry(
            id: 11,
            mediaId: 1,
            status: MediaListStatus.completed,
            score: 5,
            progress: 12,
            media: a1,
          ),
          MediaListEntry(
            id: 12,
            mediaId: 2,
            status: MediaListStatus.completed,
            score: 7,
            progress: 12,
            media: a2,
          ),
          MediaListEntry(
            id: 13,
            mediaId: 3,
            status: MediaListStatus.completed,
            score: 9,
            progress: 12,
            media: a3,
          ),
          MediaListEntry(
            id: 14,
            mediaId: 4,
            status: MediaListStatus.dropped,
            score: 3,
            progress: 2,
            media: a4,
          ),
        ],
      );

      final bdInverted = withClashAndInverted.affinityBreakdown!;
      expect(bdInverted.statusClashCount, 1);
      expect(bdInverted.relativeAlignmentPercent, lessThan(40));
      expect(
        withClashAndInverted.compatibilityPercent,
        lessThan(alignedWithBias.compatibilityPercent),
      );
    },
  );

  test('genreShares compares the share of each list, planned titles aside', () {
    MediaListEntry entry(
      int id,
      List<String> genres, {
      MediaListStatus status = MediaListStatus.completed,
    }) => MediaListEntry(
      id: id,
      mediaId: id,
      status: status,
      score: 0,
      progress: 0,
      media: Media(
        id: id,
        type: MediaType.anime,
        title: MediaTitle(userPreferred: 'Show $id'),
        genres: genres,
      ),
    );
    final mine = [
      for (var i = 0; i < 5; i++) entry(i, ['Action', if (i == 0) 'Drama']),
      entry(9, ['Horror'], status: MediaListStatus.planning),
    ];
    DuoComparison compare(List<MediaListEntry> friendEntries) =>
        DuoComparison.compute(
          me: const UserProfile(id: 1, name: 'Me'),
          friend: const UserProfile(id: 2, name: 'Friend'),
          myEntries: mine,
          friendEntries: friendEntries,
        );

    final shares = compare([
      for (var i = 0; i < 10; i++) entry(20 + i, [i < 5 ? 'Action' : 'Comedy']),
    ]).genreShares;
    expect(shares.map((s) => s.genre), ['Action', 'Comedy', 'Drama']);
    expect(shares.first.mine, 1.0);
    expect(shares.first.friend, 0.5);
    expect(shares.last.mine, 0.2);

    expect(
      compare([
        entry(20, ['Action']),
      ]).genreShares,
      isEmpty,
    );
  });
}
