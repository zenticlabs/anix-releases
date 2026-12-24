import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';

/// The title whose picture opens the Feed: the third of the "watching now"
/// [row], as the first two are in sight right below it. A shorter row leaves
/// it to the latest of [activities] about a title that is not in the row.
Media? feedPictureTitle(
  List<FollowingMediaGroup> row,
  Iterable<FeedActivityItem> activities,
) {
  if (row.length > 2) return row[2].media;
  final inRow = {for (final group in row) group.media.id};
  for (final item in activities) {
    final media = item.media;
    if (media != null && !inRow.contains(media.id)) return media;
  }
  return row.lastOrNull?.media;
}
