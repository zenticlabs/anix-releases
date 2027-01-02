import 'dart:ui';

import 'package:anix/data/repositories/phone_notification_texts.dart';
import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/models/episode_alert.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/l10n/anix_forum_labels.dart';
import 'package:anix/ui/core/l10n/domain_labels.dart';

/// Phone notification texts in the app's language.
class L10nPhoneNotificationTexts implements PhoneNotificationTexts {
  const L10nPhoneNotificationTexts(this.l10n);

  final AppLocalizations l10n;

  /// Texts for a stored language code (null = follow the device), for code
  /// that runs without a `BuildContext` (e.g. the background check).
  factory L10nPhoneNotificationTexts.forLanguage(String? code) {
    final language = code ?? PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == language,
    );
    return L10nPhoneNotificationTexts(
      lookupAppLocalizations(Locale(supported ? language : 'en')),
    );
  }

  @override
  String episodesChannelName() => l10n.episodeAlertsChannel;

  @override
  String episodesChannelDescription() => l10n.episodeAlertsChannelDescription;

  @override
  String activityChannelName() => l10n.activityAlertsChannel;

  @override
  String activityChannelDescription() => l10n.activityAlertsChannelDescription;

  @override
  String episodeTitle(EpisodeAlert alert) => alert.title;

  @override
  String episodeBody(EpisodeAlert alert) =>
      l10n.episodeAlertBody(alert.episode);

  @override
  String inboxTitle(AppNotification n) =>
      '${n.headlinePrefix(l10n)}${n.highlightText}${n.headlineSuffix(l10n)}'
          .trim();

  @override
  String inboxBody(AppNotification n) => n.detail ?? '';

  @override
  String forumChannelName() => l10n.aniXAlertsChannel;

  @override
  String forumChannelDescription() => l10n.aniXAlertsChannelDescription;

  @override
  String forumTitle(AniXThread thread) => l10n.aniXNewAnswer;

  @override
  String forumBody(AniXThread thread) =>
      '${thread.title}: ${thread.stateLabel(l10n)}';

  @override
  String announcementsChannelName() => l10n.aniXAnnouncementsChannel;

  @override
  String announcementsChannelDescription() =>
      l10n.aniXAnnouncementsChannelDescription;

  @override
  String announcementTitle(AniXAnnouncement announcement) =>
      announcement.textIn(l10n.localeName).title;

  @override
  String announcementBody(AniXAnnouncement announcement) =>
      plainReviewText(announcement.textIn(l10n.localeName).blocks);
}
