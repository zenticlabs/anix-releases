import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('FollowingMediaGroup.groupFromEntries deduplicates users and sorts', () {
    const frieren = Media(
      id: 101,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Frieren'),
      episodes: 28,
    );
    const monster = Media(
      id: 102,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Monster'),
      episodes: 74,
    );
    const finishedStuck = Media(
      id: 103,
      type: MediaType.anime,
      title: MediaTitle(userPreferred: 'Finished Stuck'),
      episodes: 11,
    );
    const alice = SocialUserSummary(id: 10, name: 'Alice');
    const bob = SocialUserSummary(id: 11, name: 'Bob');

    final groups = FollowingMediaGroup.groupFromEntries([
      const FollowingMediaEntry(
        id: 9,
        user: alice,
        status: MediaListStatus.current,
        progress: 11,
        score: 0,
        updatedAt: 999,
        media: finishedStuck,
      ),
      const FollowingMediaEntry(
        id: 1,
        user: alice,
        status: MediaListStatus.current,
        progress: 5,
        score: 0,
        updatedAt: 100,
        media: frieren,
      ),
      const FollowingMediaEntry(
        id: 2,
        user: alice,
        status: MediaListStatus.current,
        progress: 8,
        score: 0,
        updatedAt: 300,
        media: frieren,
      ),
      const FollowingMediaEntry(
        id: 3,
        user: bob,
        status: MediaListStatus.current,
        progress: 10,
        score: 0,
        updatedAt: 200,
        media: frieren,
      ),
      const FollowingMediaEntry(
        id: 4,
        user: bob,
        status: MediaListStatus.current,
        progress: 20,
        score: 0,
        updatedAt: 500,
        media: monster,
      ),
    ]);

    expect(groups.length, 2);
    expect(groups.first.media.id, 102);
    expect(groups[1].media.id, 101);
    expect(groups[1].entries.length, 2);
    expect(groups[1].entries.firstWhere((e) => e.user.id == 10).progress, 8);
    expect(groups[1].watchersLabel(ptL10n), '2 amigos');
    expect(groups.first.watchersLabel(ptL10n), 'Bob • Ep. 20');
  });

  test('parses staff and studios favourites cleanly', () {
    final favs = UserFavourites.fromJson({
      'staff': {
        'nodes': [
          {
            'id': 10,
            'name': {'full': 'Hiroyuki Sawano'},
            'image': {'large': 'https://example.com/staff.jpg'},
            'siteUrl': 'https://anilist.co/staff/10',
          },
        ],
      },
      'studios': {
        'nodes': [
          {
            'id': 20,
            'name': 'ufotable',
            'siteUrl': 'https://anilist.co/studio/20',
            'isAnimationStudio': true,
          },
        ],
      },
    });

    expect(favs.isEmpty, isFalse);
    expect(favs.staff, hasLength(1));
    expect(favs.staff.first.name, 'Hiroyuki Sawano');
    expect(favs.studios, hasLength(1));
    expect(favs.studios.first.name, 'ufotable');
    expect(favs.studios.first.isAnimationStudio, isTrue);
  });

  test('FeedActivityItem parses isSubscribed and preserves it in copyWith', () {
    final item = FeedActivityItem.fromJson({
      '__typename': 'ListActivity',
      'id': 42,
      'status': 'watched episode',
      'progress': '1 - 2',
      'createdAt': 1700000000,
      'likeCount': 1,
      'isLiked': false,
      'isSubscribed': true,
      'replyCount': 0,
      'user': {'id': 7, 'name': 'animefan'},
      'media': {
        'id': 1,
        'type': 'ANIME',
        'title': {'userPreferred': 'Cowboy Bebop'},
      },
    });

    expect(item, isNotNull);
    expect(item!.isSubscribed, isTrue);
    expect(item.summaryPrefix(ptL10n), 'Assistiu ep. 1–2 de ');
    expect(item.copyWith(isSubscribed: false).isSubscribed, isFalse);
  });

  test('a manga list activity names the chapter read', () {
    final item = FeedActivityItem.fromJson({
      '__typename': 'ListActivity',
      'id': 11,
      'status': 'read chapter',
      'progress': '12',
      'createdAt': 1700000000,
      'user': {'id': 7, 'name': 'animefan'},
      'media': {
        'id': 100,
        'type': 'MANGA',
        'title': {'userPreferred': 'Dandadan'},
      },
    });

    expect(item!.summaryPrefix(ptL10n), 'Leu cap. 12 de ');
  });
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
