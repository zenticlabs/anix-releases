import 'package:anix/domain/models/feed_models.dart';

/// Something the viewer did that AniList accepted. `UserRepository.changes`
/// tells every screen that shows the same data.
sealed class SocialChange {
  const SocialChange();
}

/// What is now different in an activity; null: as it was.
final class ActivityChanged extends SocialChange {
  const ActivityChanged(
    this.activityId, {
    this.isLiked,
    this.likeCount,
    this.isSubscribed,
    this.replyCount,
  });

  /// The like of [activity] as it is there, and nothing else of it.
  ActivityChanged.like(FeedActivityItem activity)
    : this(
        activity.id,
        isLiked: activity.isLiked,
        likeCount: activity.likeCount,
      );

  final int activityId;
  final bool? isLiked;
  final int? likeCount;
  final bool? isSubscribed;
  final int? replyCount;

  FeedActivityItem appliedTo(FeedActivityItem activity) => activity.copyWith(
    isLiked: isLiked,
    likeCount: likeCount,
    isSubscribed: isSubscribed,
    replyCount: replyCount,
  );

  /// [items] with the change made; the same list when none is the activity.
  List<FeedActivityItem> applyTo(List<FeedActivityItem> items) =>
      items.any((a) => a.id == activityId)
      ? [for (final a in items) a.id == activityId ? appliedTo(a) : a]
      : items;
}

final class ActivityPosted extends SocialChange {
  const ActivityPosted(this.activity);

  final FeedActivityItem activity;
}

final class ActivityDeleted extends SocialChange {
  const ActivityDeleted(this.activityId);

  final int activityId;
}

/// The viewer started or stopped following someone.
final class FollowChanged extends SocialChange {
  const FollowChanged(this.userId, {required this.isFollowing});

  final int userId;
  final bool isFollowing;
}

/// The viewer made a character a favourite, or no longer one.
final class CharacterFavouriteChanged extends SocialChange {
  const CharacterFavouriteChanged(this.character, {required this.isFavourite});

  final UserCharacterFavourite character;
  final bool isFavourite;
}

/// The viewer made a person a favourite, or no longer one.
final class StaffFavouriteChanged extends SocialChange {
  const StaffFavouriteChanged(this.staff, {required this.isFavourite});

  final UserStaffFavourite staff;
  final bool isFavourite;
}
