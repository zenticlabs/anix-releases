import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/l10n/domain_labels.dart';
import 'package:intl/intl.dart';

enum MediaFactKind { status, length, volumes, studio, source, dates, name }

/// A fact of a title: what it is and its value.
typedef MediaFact = ({MediaFactKind kind, String label, String value});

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

  /// "Oct 2027" for a title not out yet; null when no date is known.
  String? premiereDate(AppLocalizations l10n) =>
      isReleased ? null : fuzzyDateLabel(l10n, _startDate);

  /// Null too when the day isn't known, or went by without a premiere.
  int? daysToPremiere(DateTime now) {
    final day = _startDate.toDateTime();
    if (isReleased || day == null || startDay == null) return null;
    final days = day.difference(DateTime(now.year, now.month, now.day));
    // Rounded: a day is 23 or 25 hours long when the clock changes.
    final count = (days.inHours / 24).round();
    return count < 0 ? null : count;
  }

  /// "Sep 29, 2023 – Mar 22, 2024", or up to now while it goes on.
  String? _dates(AppLocalizations l10n) {
    final start = fuzzyDateLabel(l10n, _startDate);
    if (start == null || !isReleased) return null;
    if (isReleasing) return l10n.dateRangeOngoing(start);
    final end = fuzzyDateLabel(l10n, endDate);
    return end == null || end == start ? start : '$start – $end';
  }

  /// How it goes, how long it is, who made it, where it comes from, when it
  /// ran and its other names: only what AniList knows.
  List<MediaFact> facts(AppLocalizations l10n) {
    final names = {title.userPreferred.toLowerCase()};
    bool isNew(String? name) =>
        name != null && name.isNotEmpty && names.add(name.toLowerCase());
    final isAnime = type == MediaType.anime;
    final units = totalUnits;
    return [
      if (status != null)
        (
          kind: MediaFactKind.status,
          label: l10n.status,
          value: statusLabel(l10n),
        ),
      if (units != null)
        (
          kind: MediaFactKind.length,
          label: isAnime ? l10n.mediaEpisodes : l10n.chapters,
          value: '$units',
        ),
      if (volumes case final count? when !isAnime)
        (
          kind: MediaFactKind.volumes,
          label: l10n.mediaVolumes,
          value: '$count',
        ),
      if (mainStudio case final studio?)
        (
          kind: MediaFactKind.studio,
          label: l10n.mediaStudio,
          value: studio.name,
        ),
      if (source != null)
        (
          kind: MediaFactKind.source,
          label: l10n.statsSource,
          value: mediaSourceLabel(l10n, source),
        ),
      if (_dates(l10n) case final dates?)
        (
          kind: MediaFactKind.dates,
          label: isAnime ? l10n.mediaAired : l10n.mediaPublished,
          value: dates,
        ),
      if (isNew(title.romaji))
        (
          kind: MediaFactKind.name,
          label: l10n.titleRomajiShort,
          value: title.romaji!,
        ),
      if (isNew(title.english))
        (
          kind: MediaFactKind.name,
          label: l10n.linkLanguageEnglish,
          value: title.english!,
        ),
      if (isNew(title.nativeTitle))
        (
          kind: MediaFactKind.name,
          label: l10n.titleNativeShort,
          value: title.nativeTitle!,
        ),
    ];
  }

  /// The one studio that made an anime; null when several did.
  MediaStudio? get mainStudio {
    if (type != MediaType.anime) return null;
    final main = studios.where((studio) => studio.isMain).toList();
    return main.length == 1 ? main.single : null;
  }
}
