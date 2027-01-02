import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/models/episode_alert.dart';
import 'package:anix/domain/models/notification_models.dart';

/// Texts of the notifications shown on the phone and of their Android
/// channels, in the user's language. Built by the UI layer
/// (`L10nPhoneNotificationTexts`) and injected, since notifications are
/// also posted from the background, where there is no `BuildContext`.
abstract interface class PhoneNotificationTexts {
  String episodesChannelName();
  String episodesChannelDescription();
  String activityChannelName();
  String activityChannelDescription();
  String episodeTitle(EpisodeAlert alert);
  String episodeBody(EpisodeAlert alert);

  /// The inbox item's sentence, e.g. "haruo liked your activity".
  String inboxTitle(AppNotification notification);

  /// More about it (the reason AniList gives); may be empty.
  String inboxBody(AppNotification notification);

  String forumChannelName();
  String forumChannelDescription();

  /// That AniX has something new about [thread], and what.
  String forumTitle(AniXThread thread);
  String forumBody(AniXThread thread);

  String announcementsChannelName();
  String announcementsChannelDescription();
  String announcementTitle(AniXAnnouncement announcement);
  String announcementBody(AniXAnnouncement announcement);
}
