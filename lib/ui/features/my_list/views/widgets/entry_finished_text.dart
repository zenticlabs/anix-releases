import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/finished_titles_summary.dart';
import 'package:anix/ui/core/l10n/l10n.dart';

/// "11 hours in 18 days": how long a finished title is and how long it took.
/// How often it was seen again is told by its sheet.
String entryFinishedAmount(AppLocalizations l10n, MediaListEntry entry) {
  final isManga = entry.media.type == MediaType.manga;
  final units = FinishedTitlesSummary.unitsOf(entry);
  final minutes = FinishedTitlesSummary.minutesOf(entry);
  final days = FinishedTitlesSummary.daysOf(entry);
  final amount = minutes != null
      ? _time(l10n, minutes)
      : isManga
      ? l10n.chaptersCount(units)
      : l10n.seriesEpisodes(units);
  if (units <= 0) return '';
  return days == null ? amount : l10n.amountInSpan(amount, _span(l10n, days));
}

String _time(AppLocalizations l10n, int minutes) => minutes < 60
    ? l10n.minutesCount(minutes)
    : l10n.hoursCount((minutes / 60).round());

String _span(AppLocalizations l10n, int days) {
  if (days < 45) return l10n.daysCount(days);
  final months = (days / 30.44).round();
  return months < 12
      ? l10n.monthsCount(months)
      : l10n.yearsCount((days / 365.25).round());
}
