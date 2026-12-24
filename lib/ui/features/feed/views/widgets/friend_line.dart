import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';

/// The line under a person's name: what they are on now, when known, or how
/// many anime they have; null when neither is known.
String? friendLine(
  AppLocalizations l10n,
  SocialUserSummary user, {
  Media? watching,
}) {
  if (watching != null) {
    final title = watching.title.userPreferred;
    return watching.type == MediaType.manga
        ? l10n.readingTitleLine(title)
        : l10n.watchingTitleLine(title);
  }
  final count = user.animeCount;
  return count == null ? null : l10n.animeOnListCount(count);
}
