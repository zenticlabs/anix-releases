import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/feed_picture.dart';
import 'package:flutter_test/flutter_test.dart';

Media _media(int id, {bool banner = true}) => Media(
  id: id,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: 'Title $id'),
  bannerImage: banner ? 'https://example.com/$id.jpg' : null,
);

FollowingMediaGroup _group(int id, {bool banner = true}) => FollowingMediaGroup(
  media: _media(id, banner: banner),
  entries: const [],
  latestUpdatedAt: 1,
);

FeedActivityItem _activity(int id, {bool banner = true}) => FeedActivityItem(
  id: id,
  kind: FeedActivityKind.list,
  user: const SocialUserSummary(id: 2, name: 'Bob'),
  createdAt: 1,
  likeCount: 0,
  isLiked: false,
  replyCount: 0,
  media: _media(id, banner: banner),
);

void main() {
  test('is the third title of the row', () {
    final row = [_group(1), _group(2), _group(3), _group(4)];
    expect(feedPictureTitle(row, [_activity(9)])?.id, 3);
  });

  test('stays on the title in turn when it has no banner', () {
    final row = [_group(1), _group(2), _group(3, banner: false), _group(4)];
    expect(feedPictureTitle(row, [_activity(9)])?.id, 3);
    expect(feedPictureTitle([], [_activity(5, banner: false)])?.id, 5);
  });

  test('a short or empty row takes it from the activities, not repeating a '
      'card', () {
    final activities = [_activity(1), _activity(9)];
    expect(feedPictureTitle([_group(1)], activities)?.id, 9);
    expect(feedPictureTitle([_group(1), _group(2)], activities)?.id, 9);
    expect(feedPictureTitle([], activities)?.id, 1);
  });

  test('falls back to what there is', () {
    expect(feedPictureTitle([_group(1)], [_activity(1)])?.id, 1);
    expect(feedPictureTitle([], []), isNull);
  });
}
