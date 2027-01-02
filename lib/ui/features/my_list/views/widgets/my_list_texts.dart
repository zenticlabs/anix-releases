import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/finished_titles_summary.dart';
import 'package:anix/domain/utils/list_time.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_finished_text.dart';
import 'package:flutter/material.dart';

/// A line with a number that changes in it.
typedef CountedLine = ({String before, int number, String after});

/// What stands under the lists' tabs: how much of the open one is left or how
/// long it takes, or how many titles it has where nothing else is known.
String myListSummary(AppLocalizations l10n, MyListViewModel vm) {
  final entries = vm.statusEntries;
  final titles = l10n.titlesCount(entries.length);
  final status = vm.customList == null ? vm.selectedStatus : null;
  int unitsLeft() => entries.map(ListTime.unitsLeft).fold(0, (a, b) => a + b);
  String counted(int count, String Function(int count) text) =>
      count == 0 ? titles : text(count);
  if (vm.selectedType == MediaType.manga) {
    if (status == MediaListStatus.planning) {
      final left = unitsLeft();
      return left == 0 ? titles : l10n.chaptersToRead(left);
    }
    final read = entries.fold(0, (sum, entry) => sum + entry.progress);
    return read == 0 ? titles : l10n.chaptersRead('$read');
  }
  switch (status) {
    case MediaListStatus.current:
      return counted(unitsLeft(), l10n.listEpisodesRemaining);
    case MediaListStatus.repeating:
      return counted(ListTime.hoursLeft(entries), l10n.listHoursRemaining);
    case MediaListStatus.planning:
      return counted(ListTime.hoursLeft(entries), l10n.listHoursToWatch);
    case MediaListStatus.paused:
      return counted(ListTime.hoursLeft(entries), l10n.listHoursToFinish);
    case MediaListStatus.completed:
      final mean = FinishedTitlesSummary.meanOf(entries);
      return [
        counted(ListTime.hoursSeen(entries), l10n.listHoursWatched),
        if (mean > 0) l10n.meanOf(formatOwnScore(mean)),
      ].join('  •  ');
    case MediaListStatus.dropped || null:
      return counted(ListTime.hoursSeen(entries), l10n.listHoursWatched);
  }
}

const _mark = '\u0000';

/// "Episode 12 of 28", around its number; null for a title not started whose
/// length is said instead ([myListAmount]).
/// [isShort]: "12 of 28".
CountedLine? myListProgress(
  AppLocalizations l10n,
  MediaListEntry entry, {
  bool isShort = false,
}) {
  final total = entry.media.totalUnits;
  if (entry.progress == 0 && total != null) return null;
  final isManga = entry.media.type == MediaType.manga;
  final text = switch (total) {
    null => isManga ? l10n.listChapter(_mark) : l10n.listEpisode(_mark),
    _ when isShort => l10n.listNumberOf(_mark, total),
    _ =>
      isManga
          ? l10n.listChapterOf(_mark, total)
          : l10n.listEpisodeOf(_mark, total),
  };
  return _counted(text, entry.progress);
}

CountedLine _counted(String text, int number) {
  final [before, after] = text.split(_mark);
  return (before: before, number: number, after: after);
}

/// How far a title is, on its cover: "5 of 12", "Ep 1168".
CountedLine myListCoverProgress(AppLocalizations l10n, MediaListEntry entry) =>
    _counted(switch (entry.media.totalUnits) {
      final total? => l10n.listNumberOf(_mark, total),
      null when entry.media.type == MediaType.manga => l10n.listChapterShort(
        _mark,
      ),
      null => l10n.listEpisodeShort(_mark),
    }, entry.progress);

/// How long a title is, on its cover: "24 ep", or that it is still to come.
String myListCoverLength(AppLocalizations l10n, Media media) {
  if (!media.isReleased) return l10n.listSoon;
  return switch (media.totalUnits) {
    null => ListQuickFilter.releasing.label(l10n),
    final total when media.type == MediaType.manga => l10n.listChaptersShort(
      total,
    ),
    final total => l10n.listEpisodesShort(total),
  };
}

/// What the viewer wrote about a title, in one line; null when nothing.
String? myListNote(MediaListEntry entry) {
  final note = entry.notes?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
  return note.isEmpty ? null : note;
}

/// "Stopped at 3 of 16"; null for a title not dropped, or before its first
/// episode.
String? myListStopped(AppLocalizations l10n, MediaListEntry entry) {
  final MediaListEntry(:status, :progress, :media) = entry;
  if (status != MediaListStatus.dropped || progress == 0) return null;
  return switch (media.totalUnits) {
    null => l10n.listStoppedAt(progress),
    final total => l10n.listStoppedAtOf(progress, total),
  };
}

/// How long a title is, or how long a finished one took.
String myListAmount(AppLocalizations l10n, MediaListEntry entry) {
  final media = entry.media;
  if (entry.status == MediaListStatus.completed) {
    return entryFinishedAmount(l10n, entry);
  }
  if (!media.isReleased) {
    final airs = media.nextAiringEpisode?.airingDateTime;
    return airs == null
        ? l10n.premieresSoon
        : l10n.premieresInDays(_daysUntil(airs));
  }
  final total = media.totalUnits;
  if (total == null) return ListQuickFilter.releasing.label(l10n);
  final minutes = FinishedTitlesSummary.minutesOf(entry);
  return [
    media.type == MediaType.manga
        ? l10n.chaptersCount(total)
        : l10n.seriesEpisodes(total),
    if (minutes != null && entry.status == MediaListStatus.planning)
      minutes < 60
          ? l10n.minutesCount(minutes)
          : l10n.hoursCount((minutes / 60).round()),
  ].join('  •  ');
}

/// How many episodes of an airing title are out and not seen; 0 for the rest.
int myListToWatch(MediaListEntry entry) {
  if (entry.media.airedEpisodes == null || !entry.isFollowed) return 0;
  return ListTime.unitsLeft(
    // Only what is out counts, even where the end is known.
    entry.copyWith(progress: entry.progress + _toCome(entry.media)),
  );
}

int _toCome(Media media) {
  final total = media.totalUnits;
  return total == null ? 0 : total - media.airedEpisodes!;
}

/// "Next in 2 days", for a title seen up to what is out; [isShort]: "in 2 days".
String? myListNext(
  BuildContext context,
  MediaListEntry entry, {
  bool isShort = false,
}) {
  if (!entry.isCaughtUp || !entry.isFollowed) return null;
  final l10n = context.l10n;
  final airs = entry.media.nextAiringEpisode!.airingDateTime;
  final days = _daysUntil(airs);
  if (days <= 0) {
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(airs),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return isShort ? l10n.listComesToday(time) : l10n.listNextToday(time);
  }
  if (isShort) {
    return days < 14
        ? l10n.listComesInDays(days)
        : l10n.listComesInWeeks((days / 7).round());
  }
  return days < 14
      ? l10n.listNextInDays(days)
      : l10n.listNextInWeeks((days / 7).round());
}

/// "16 episodes left"; null before the first and without a known end.
String? myListLeft(AppLocalizations l10n, MediaListEntry entry) {
  if (entry.media.totalUnits == null || entry.progress == 0) return null;
  final left = ListTime.unitsLeft(entry);
  if (left == 0) return null;
  return entry.media.type == MediaType.manga
      ? l10n.listChaptersLeft(left)
      : l10n.listEpisodesLeft(left);
}

/// Calendar days from today, whatever the hour or the clock's changes.
int _daysUntil(DateTime moment) {
  final now = DateTime.now(), then = moment.toLocal();
  return DateTime.utc(
    then.year,
    then.month,
    then.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

/// What a row says under its line: what is out to watch, else when the next
/// one airs, else a note of its list.
({String text, Color color, bool isStrong})? myListThird(
  BuildContext context,
  MediaListEntry entry, {
  required bool isShort,
  required bool isLarge,
  required bool isBestPick,
}) {
  ({String text, Color color, bool isStrong}) quiet(String text) =>
      (text: text, color: HorizonColors.textDim, isStrong: false);
  final l10n = context.l10n;
  final toWatch = myListToWatch(entry);
  if (toWatch > 0) {
    return (
      text: l10n.countToWatch(toWatch),
      color: HorizonColors.accent,
      isStrong: true,
    );
  }
  if (myListNext(context, entry, isShort: isShort) case final next?) {
    return (text: next, color: HorizonColors.textSoft, isStrong: false);
  }
  switch (entry.status) {
    case MediaListStatus.completed:
      final note = isShort ? null : myListNote(entry);
      return note == null ? null : quiet(note);
    case MediaListStatus.planning:
      return isBestPick ? quiet(l10n.listBestPickToday) : null;
    case MediaListStatus.dropped:
      return null;
    case MediaListStatus.current ||
        MediaListStatus.repeating ||
        MediaListStatus.paused:
      final left = isLarge ? myListLeft(l10n, entry) : null;
      return left == null ? null : quiet(left);
  }
}
