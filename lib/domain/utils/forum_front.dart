import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_user.dart';

/// What opens the forum, read from the threads with the latest answers:
/// AniList has no order for what is busy now.
class ForumFront {
  const ForumFront._({
    this.busiest = const [],
    this.picture,
    this.lastRepliers = const [],
    this.lastReplyAt = 0,
  });

  static const ForumFront empty = ForumFront._();

  factory ForumFront.of(List<ForumThread> threads, {required DateTime now}) {
    final oldest = now.subtract(_newFor).millisecondsSinceEpoch ~/ 1000;
    // The most answered of all are challenges and games opened years ago.
    final busiest = [
      for (final thread in threads)
        if (_hasPicture(thread.media) &&
            thread.createdAt >= oldest &&
            thread.replyCount > 0)
          thread,
    ]..sort((a, b) => b.replyCount.compareTo(a.replyCount));
    final shown = busiest.take(_busiestShown).toList();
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
      busiest: shown,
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

  /// How long a thread counts as new.
  static const Duration _newFor = Duration(days: 14);
  static const int _busiestShown = 6;

  /// The new threads about a title with the most answers.
  final List<ForumThread> busiest;

  /// The title whose picture is on top: not one of the [busiest], in sight
  /// right below it, when there is another.
  final Media? picture;

  /// Who answered last, each person once.
  final List<SocialUserSummary> lastRepliers;
  final int lastReplyAt;

  static bool _hasPicture(Media? media) =>
      media != null && (media.bannerImage ?? media.bestCover) != null;
}
