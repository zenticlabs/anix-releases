import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/anilist_text_cleaner.dart';
import 'package:anix/domain/utils/json_reading.dart';

enum AniListNotificationCategory {
  all,
  activity,
  airing,
  follows,
  media;

  List<String>? get apiTypes => switch (this) {
    AniListNotificationCategory.all => null,
    AniListNotificationCategory.activity => const [
      'ACTIVITY_REPLY',
      'ACTIVITY_REPLY_SUBSCRIBED',
      'ACTIVITY_LIKE',
      'ACTIVITY_REPLY_LIKE',
      'ACTIVITY_MENTION',
      'ACTIVITY_MESSAGE',
    ],
    AniListNotificationCategory.airing => const ['AIRING'],
    AniListNotificationCategory.follows => const [
      'FOLLOWING',
      'FOLLOW_REQUEST',
      'FOLLOW_REQUEST_ACCEPTED',
    ],
    AniListNotificationCategory.media => const [
      'RELATED_MEDIA_ADDITION',
      'MEDIA_DATA_CHANGE',
      'MEDIA_MERGE',
      'MEDIA_DELETION',
    ],
  };
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.createdAt,
    this.isUnread = false,
    this.user,
    this.media,
    this.activityId,
    this.threadId,
    this.commentId,
    this.episode,
    this.contextText = '',
    this.deletedMediaTitle,
    this.reason,
  });

  final int id;
  final String type;
  final int createdAt;
  final bool isUnread;
  final SocialUserSummary? user;
  final Media? media;
  final int? activityId;

  /// The discussion of AniList's forum it is about, and the comment in it.
  final int? threadId;
  final int? commentId;
  final int? episode;
  final String contextText;
  final String? deletedMediaTitle;
  final String? reason;

  DateTime get createdDate => DateTime.fromMillisecondsSinceEpoch(
    createdAt * 1000,
    isUtc: true,
  ).toLocal();

  AppNotification copyWith({bool? isUnread}) {
    return AppNotification(
      id: id,
      type: type,
      createdAt: createdAt,
      isUnread: isUnread ?? this.isUnread,
      user: user,
      media: media,
      activityId: activityId,
      threadId: threadId,
      commentId: commentId,
      episode: episode,
      contextText: contextText,
      deletedMediaTitle: deletedMediaTitle,
      reason: reason,
    );
  }

  /// Why AniList did what it tells; null when it doesn't say.
  String? get detail {
    final cleaned = reason?.trim() ?? '';
    return cleaned.isEmpty ? null : cleaned;
  }

  String get highlightText {
    if (user != null) return user!.name;
    if (media != null) return media!.title.userPreferred;
    if (deletedMediaTitle != null && deletedMediaTitle!.trim().isNotEmpty) {
      return deletedMediaTitle!.trim();
    }
    return '';
  }

  static AppNotification? fromJson(Map<String, dynamic> json) {
    final id = json.integer('id');
    if (id <= 0) return null;

    final user = json.objectOrNull('user');
    final media = json.objectOrNull('media');

    String? filled(Map<String, dynamic> from, String key) {
      final text = from.text(key);
      return text.trim().isEmpty ? null : text;
    }

    final message = filled(json.object('message'), 'message');
    return AppNotification(
      id: id,
      type: json.text('type', json.text('__typename', 'UNKNOWN')).trim(),
      createdAt: json.integer('createdAt'),
      user: user == null ? null : SocialUserSummary.fromJson(user),
      media: media == null ? null : Media.fromJson(media),
      activityId: json.integerOrNull('activityId'),
      threadId:
          json.integerOrNull('threadId') ??
          json.object('thread').integerOrNull('id'),
      commentId: json.integerOrNull('commentId'),
      episode: json.integerOrNull('episode'),
      contextText:
          filled(json, 'context') ??
          [
            for (final part in json.texts('contexts'))
              if (part.trim().isNotEmpty) part.trim(),
          ].join(' '),
      deletedMediaTitle:
          filled(json, 'deletedMediaTitle') ??
          json.textOrNull('submittedTitle'),
      reason:
          filled(json, 'reason') ??
          filled(json, 'notes') ??
          (message == null ? null : cleanAniListMarkup(message)),
    );
  }
}

/// Notifications shown as one row: a single one, or every "episode aired" of
/// the same title, newest first.
class NotificationGroup {
  const NotificationGroup(this.items);

  final List<AppNotification> items;

  AppNotification get latest => items.first;
  bool get isGrouped => items.length > 1;
  bool get hasUnread => items.any((n) => n.isUnread);

  /// The first and last episode when none is missing in between; else null.
  ({int first, int last})? get episodeRange {
    final episodes = {for (final n in items) ?n.episode};
    if (episodes.length != items.length) return null;
    final sorted = episodes.toList()..sort();
    if (sorted.last - sorted.first != sorted.length - 1) return null;
    return (first: sorted.first, last: sorted.last);
  }

  /// Joins the episodes of each title at its newest notification and keeps
  /// the order of everything else.
  static List<NotificationGroup> groupEpisodes(List<AppNotification> items) {
    final groups = <List<AppNotification>>[];
    final byMedia = <int, List<AppNotification>>{};
    for (final item in items) {
      final mediaId = item.type == 'AIRING' && item.episode != null
          ? item.media?.id
          : null;
      final existing = mediaId == null ? null : byMedia[mediaId];
      if (existing != null) {
        existing.add(item);
        continue;
      }
      final group = [item];
      groups.add(group);
      if (mediaId != null) byMedia[mediaId] = group;
    }
    return [for (final group in groups) NotificationGroup(group)];
  }
}

typedef NotificationsPage = AniListPage<AppNotification>;

class NotificationPreferences {
  const NotificationPreferences({
    required this.airingNotifications,
    required this.options,
  });

  final bool airingNotifications;
  final Map<String, bool> options;

  bool isEnabled(String type) => options[type] ?? true;

  NotificationPreferences copyWith({
    bool? airingNotifications,
    Map<String, bool>? options,
  }) {
    return NotificationPreferences(
      airingNotifications: airingNotifications ?? this.airingNotifications,
      options: options ?? this.options,
    );
  }

  List<Map<String, dynamic>> toOptionInputs() {
    return options.entries
        .map(
          (entry) => <String, dynamic>{
            'type': entry.key,
            'enabled': entry.value,
          },
        )
        .toList();
  }

  factory NotificationPreferences.fromViewerJson(Map<String, dynamic> viewer) {
    final options = viewer.object('options');
    return NotificationPreferences(
      airingNotifications: options.flag('airingNotifications', fallback: true),
      options: {
        for (final option in options.objects('notificationOptions'))
          if ((option['type'], option['enabled']) case (
            final String type,
            final bool enabled,
          ) when type.isNotEmpty)
            type: enabled,
      },
    );
  }
}
