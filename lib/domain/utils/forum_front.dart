import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_user.dart';

/// What opens the forum, read from the threads with the latest answers so
/// that it takes no request of its own.
class ForumFront {
  const ForumFront._({
    this.episodes = const [],
    this.picture,
    this.lastRepliers = const [],
    this.lastReplyAt = 0,
  });

  static const ForumFront empty = ForumFront._();

  factory ForumFront.of(List<ForumThread> threads, {required DateTime now}) {
    final oldest = now.subtract(_newFor).millisecondsSinceEpoch ~/ 1000;
    final episodes = [
      for (final thread in threads)
        if (thread.isRelease &&
            thread.media?.bestCover != null &&
            thread.createdAt >= oldest)
          thread,
    ]..sort((a, b) => b.replyCount.compareTo(a.replyCount));
    final shown = episodes.take(_episodesShown).toList();
    final inRow = {for (final thread in shown) thread.media!.id};
    final repliers = <int, SocialUserSummary>{};
    var lastReplyAt = 0;
    for (final thread in threads) {
      final replier = thread.lastReplier;
      if (thread.replyCount == 0 || replier == null) continue;
      repliers.putIfAbsent(replier.id, () => replier);
      if (thread.repliedAt > lastReplyAt) lastReplyAt = thread.repliedAt;
    }
    return ForumFront._(
      episodes: shown,
      picture:
          threads
              .map((thread) => thread.media)
              .where(
                (media) => _hasPicture(media) && !inRow.contains(media!.id),
              )
              .firstOrNull ??
          shown.lastOrNull?.media,
      lastRepliers: repliers.values.take(3).toList(),
      lastReplyAt: lastReplyAt,
    );
  }

  static const Duration _newFor = Duration(days: 7);
  static const int _episodesShown = 12;

  /// The discussions of the week's episodes and chapters, the most answered
  /// first.
  final List<ForumThread> episodes;

  /// The title whose picture is on top: not one of the [episodes], in sight
  /// right below it, when there is another.
  final Media? picture;

  /// Who answered last, each person once.
  final List<SocialUserSummary> lastRepliers;
  final int lastReplyAt;

  static bool _hasPicture(Media? media) =>
      media != null && (media.bannerImage ?? media.bestCover) != null;
}
