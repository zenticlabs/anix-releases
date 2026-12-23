import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';

/// When something was posted; empty when AniList doesn't say.
String forumDate(AppLocalizations l10n, int seconds) {
  if (seconds <= 0) return '';
  final date = DateTime.fromMillisecondsSinceEpoch(seconds * 1000);
  return formatActivityRelativeTime(l10n, date);
}
