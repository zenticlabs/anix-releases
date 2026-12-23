import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/anilist_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AniListLink link(String path) =>
      AniListLink.tryParse('https://anilist.co/$path')!;

  test('tells what an AniList address is about', () {
    final buggy = link('character/2754/Buggy-the-Clown');
    expect(
      (buggy.kind, buggy.id, buggy.name),
      (AniListLinkKind.character, 2754, 'Buggy the Clown'),
    );
    expect(link('staff/96881/Eiichiro-Oda').kind, AniListLinkKind.staff);
    final manga = link('manga/30013/One-Piece/');
    expect(
      (manga.kind, manga.id, manga.mediaType),
      (AniListLinkKind.media, 30013, MediaType.manga),
    );
    expect(link('anime/21').mediaType, MediaType.anime);
    final user = link('user/saber734/');
    expect((user.kind, user.name), (AniListLinkKind.user, 'saber734'));
    expect(link('activity/316183756').kind, AniListLinkKind.activity);
    final comment = link('forum/thread/4446/comment/1119892');
    expect(
      (comment.kind, comment.id, comment.commentId),
      (AniListLinkKind.thread, 4446, 1119892),
    );
    expect(link('forum/thread/4446').commentId, isNull);
  });

  test('leaves other addresses alone', () {
    for (final other in [
      'https://anilist.co/character/',
      'https://anilist.co/search/anime/this-season',
      'https://anilist.co/user/someone/animelist',
      'https://anilist.co/user/123',
      'https://anilist.co/forum/recent',
      'https://anilist.co/anime/%ZZ',
      'https://example.com/character/2754',
      'not an address',
    ]) {
      expect(AniListLink.tryParse(other), isNull, reason: other);
    }
  });
}
