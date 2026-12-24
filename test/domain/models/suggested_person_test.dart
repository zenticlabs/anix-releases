import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/suggested_person.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _update(
  int userId,
  int mediaId, {
  bool isFollowing = false,
  bool isBlocked = false,
}) => {
  'user': {
    'id': userId,
    'name': 'u$userId',
    'isFollowing': isFollowing,
    'isBlocked': isBlocked,
  },
  'media': {
    'id': mediaId,
    'type': 'ANIME',
    'title': {'userPreferred': 'T$mediaId'},
  },
};

void main() {
  test('who shares more comes first, then who has the rarer title', () {
    final people = SuggestedPerson.fromUpdates([
      _update(1, 100),
      _update(2, 100),
      _update(3, 200),
      _update(4, 100),
      _update(4, 200),
      _update(4, 200),
      const {},
    ], viewerId: 99);
    expect([for (final person in people) person.user.id], [4, 3, 1, 2]);
    expect([for (final media in people.first.shared) media.id], [200, 100]);
  });

  test('leaves out the viewer, friends and blocked people', () {
    final people = SuggestedPerson.fromUpdates([
      _update(99, 100),
      _update(1, 100, isFollowing: true),
      _update(2, 100, isBlocked: true),
    ], viewerId: 99);
    expect(people, isEmpty);
  });

  test('starts from the titles the viewer is on, the latest first', () {
    MediaListEntry entry(int id, MediaListStatus status, int updatedAt) =>
        MediaListEntry(
          id: id,
          mediaId: id,
          progress: 0,
          score: 0,
          media: Media(
            id: id,
            type: MediaType.anime,
            title: const MediaTitle(userPreferred: 'T'),
          ),
          status: status,
          updatedAt: updatedAt,
        );
    expect(
      SuggestedPerson.titlesToMatch([
        entry(1, MediaListStatus.current, 10),
        entry(2, MediaListStatus.completed, 30),
        entry(3, MediaListStatus.repeating, 20),
      ]),
      [3, 1],
    );
  });
}
