import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/l10n/domain_labels.dart';
import 'package:intl/intl.dart';

/// A fact of a title: what it is and its value.
typedef MediaFact = ({String label, String value});

/// [date] with the parts AniList knows ("Sep 29, 2023", "Oct 2027", "2027");
/// null without a year.
String? fuzzyDateLabel(AppLocalizations l10n, FuzzyDate date) {
  final day = date.toDateTime();
  if (day == null) return null;
  final format = date.month == null
      ? DateFormat.y(l10n.localeName)
      : date.day == null
      ? DateFormat.yMMM(l10n.localeName)
      : DateFormat.yMMMd(l10n.localeName);
  return format.format(day);
}

/// What a title's page says of it.
extension MediaInfoLabels on Media {
  FuzzyDate get _startDate =>
      FuzzyDate(year: startYear, month: startMonth, day: startDay);

  bool get _isStopped => status == 'CANCELLED' || status == 'HIATUS';

  /// "TV • Fall 2023 • 24 min"; a manga says how it goes instead of how long
  /// an episode is: "Manga • 2020 • Releasing".
  String headline(AppLocalizations l10n) => [
    formatLabel(l10n),
    if (season case final season? when seasonYear != null)
      '${season.label(l10n)} $seasonYear'
    else if (releaseYear case final year?)
      '$year',
    if (type == MediaType.manga)
      statusLabel(l10n)
    else if (duration case final minutes? when minutes > 0)
      l10n.minutesEach(minutes),
  ].join(' • ');

  /// "Premieres Oct 2027" for a title not out yet; "Not Yet Released" when
  /// no date is known.
  String? premiereLine(AppLocalizations l10n) {
    if (isReleased) return null;
    final date = fuzzyDateLabel(l10n, _startDate);
    return date == null ? statusLabel(l10n) : l10n.premieresOn(date);
  }

  /// "Sep 29, 2023 – Mar 22, 2024", or up to now while it goes on.
  String? _dates(AppLocalizations l10n) {
    final start = fuzzyDateLabel(l10n, _startDate);
    if (start == null || !isReleased) return null;
    if (isReleasing) return l10n.dateRangeOngoing(start);
    final end = fuzzyDateLabel(l10n, endDate);
    return end == null || end == start ? start : '$start – $end';
  }

  /// The other names of the title, where it comes from, how long it is and
  /// when it ran: only what AniList knows.
  List<MediaFact> facts(AppLocalizations l10n) {
    final names = {title.userPreferred.toLowerCase()};
    bool isNew(String? name) =>
        name != null && name.isNotEmpty && names.add(name.toLowerCase());
    final isAnime = type == MediaType.anime;
    return [
      if (isNew(title.romaji))
        (label: l10n.titleRomajiShort, value: title.romaji!),
      if (isNew(title.english))
        (label: l10n.linkLanguageEnglish, value: title.english!),
      if (isNew(title.nativeTitle))
        (label: l10n.titleNativeShort, value: title.nativeTitle!),
      if (source != null)
        (label: l10n.statsSource, value: mediaSourceLabel(l10n, source)),
      if (isAnime && _isStopped) (label: l10n.status, value: statusLabel(l10n)),
      if (episodes case final count? when isAnime)
        (label: l10n.mediaEpisodes, value: '$count'),
      if (chapters case final count? when !isAnime)
        (label: l10n.chapters, value: '$count'),
      if (volumes case final count? when !isAnime)
        (label: l10n.mediaVolumes, value: '$count'),
      if (_dates(l10n) case final dates?)
        (label: isAnime ? l10n.mediaAired : l10n.mediaPublished, value: dates),
    ];
  }
}
