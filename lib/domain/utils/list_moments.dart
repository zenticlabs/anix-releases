import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/list_moment_memory.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/list_milestones.dart';
import 'package:anix/domain/utils/list_time.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/domain/utils/planned_suggestions.dart';

/// Chooses what the list says when it opens, from the list alone.
abstract final class ListMoments {
  /// How close a round number has to be.
  static const near = 10;

  /// How long without a change makes a title a stopped one.
  static const stoppedDays = 60;

  /// How long until the same stopped title, or "almost out", comes back.
  static const restDays = 90;

  /// How long until a title nearly done, with as much left as before, comes
  /// back.
  static const nearlyDoneRestDays = 7;

  /// After so many in a row that led to nothing, stopped titles are left alone.
  static const maxIgnored = 3;

  /// How late an anniversary may be told, and how far apart two are.
  static const anniversaryDays = 7;

  /// The most telling moment of [type]'s list, the rarest first; null on an
  /// ordinary day. Manga only has its round numbers. [lovedFrom] is the
  /// lowest score, in the viewer's system, of a title worth an anniversary.
  static ListMoment? pick(
    List<MediaListEntry> entries, {
    required MediaType type,
    required DateTime now,
    required ListMomentMemory memory,
    required double lovedFrom,
  }) {
    if (type == MediaType.manga) return _roundNumber(entries, type);
    final today = ListMomentMemory.dayOf(now);
    // Those being watched, a second time too.
    final open = MediaListQuery.entriesForStatus(
      entries,
      MediaListStatus.current,
    );
    // The list opens with this one, large: its row says all there is to say.
    final first = MediaListQuery.latest([
      for (final entry in open)
        if (entry.canStep) entry,
    ]);
    final others = [
      for (final entry in open)
        if (entry.mediaId != first?.mediaId) entry,
    ];
    return _anniversary(entries, now, memory, lovedFrom) ??
        _roundNumber(entries, type) ??
        _lastMonth(entries, now, memory) ??
        _nearlyDone(others, today, memory) ??
        _stopped(others, today, memory) ??
        _lastTitle(entries, open, now, memory);
  }

  /// [moment] as [entries] now have it; null when it no longer holds.
  static ListMoment? follow(ListMoment moment, List<MediaListEntry> entries) {
    MediaListEntry? find(int id) =>
        entries.where((entry) => entry.mediaId == id).firstOrNull;
    switch (moment) {
      case RoundNumberMoment(:final goal, :final type):
        final left = goal - ListTotals.of(entries).units;
        return RoundNumberMoment(
          goal: goal,
          left: left < 0 ? 0 : left,
          type: type,
        );
      case NearlyDoneMoment(entry: MediaListEntry(:final mediaId)):
        final entry = find(mediaId);
        if (entry == null) return null;
        if (entry.status == MediaListStatus.completed) {
          return NearlyDoneMoment(entry, left: 0);
        }
        final left = ListTime.unitsLeft(entry);
        return _isOpen(entry) && left <= 2
            ? NearlyDoneMoment(entry, left: left)
            : null;
      case StoppedMoment(entry: final before):
        final entry = find(before.mediaId);
        if (entry == null || !_isOpen(entry)) {
          return null;
        }
        return StoppedMoment(before, isBack: entry.progress > before.progress);
      case AnniversaryMoment(:final entry):
        return find(entry.mediaId) == null ? null : moment;
      case LastTitleMoment():
        final open = MediaListQuery.entriesForStatus(
          entries,
          MediaListStatus.current,
        );
        return open.length == 1 ? moment : null;
      case LastMonthMoment():
        return moment;
    }
  }

  /// The next round number after [units]: every 100 up to 1,000, then every
  /// 500.
  static int nextGoal(int units) {
    final every = units < 1000 ? 100 : 500;
    return (units ~/ every + 1) * every;
  }

  static RoundNumberMoment? _roundNumber(
    List<MediaListEntry> entries,
    MediaType type,
  ) {
    final units = ListTotals.of(entries).units;
    final goal = nextGoal(units);
    return goal - units > near
        ? null
        : RoundNumberMoment(goal: goal, left: goal - units, type: type);
  }

  static AnniversaryMoment? _anniversary(
    List<MediaListEntry> entries,
    DateTime now,
    ListMomentMemory memory,
    double lovedFrom,
  ) {
    final today = ListMomentMemory.dayOf(now);
    final last = memory.anniversary;
    if (last != null && today - last < anniversaryDays) return null;
    AnniversaryMoment? best;
    for (final entry in entries) {
      final date = entry.completedAt;
      final (month, day) = (date.month, date.day);
      if (entry.status != MediaListStatus.completed ||
          entry.score < lovedFrom ||
          date.year == null ||
          month == null ||
          day == null ||
          entry.score <= (best?.entry.score ?? 0)) {
        continue;
      }
      // Around New Year the day may belong to the year before.
      for (final year in [now.year, now.year - 1]) {
        final late = today - ListMomentMemory.dayOf(DateTime(year, month, day));
        final years = year - date.year!;
        if (years > 0 && late >= 0 && late < anniversaryDays) {
          best = AnniversaryMoment(entry, years: years);
        }
      }
    }
    return best;
  }

  /// Told in the first week of the month.
  static LastMonthMoment? _lastMonth(
    List<MediaListEntry> entries,
    DateTime now,
    ListMomentMemory memory,
  ) {
    if (now.day > 7 || memory.month == ListMomentMemory.monthOf(now)) {
      return null;
    }
    final month = DateTime(now.year, now.month - 1);
    final finished = [
      for (final entry in entries)
        if (entry.status == MediaListStatus.completed &&
            entry.completedAt.year == month.year &&
            entry.completedAt.month == month.month)
          entry,
    ];
    if (finished.isEmpty) return null;
    return LastMonthMoment(
      month: month,
      titles: finished.length,
      hours: ListTime.hoursSeen(finished),
      best: finished.reduce((a, b) => b.score > a.score ? b : a).media,
    );
  }

  static NearlyDoneMoment? _nearlyDone(
    List<MediaListEntry> open,
    int today,
    ListMomentMemory memory,
  ) {
    NearlyDoneMoment? best;
    for (final entry in open) {
      final total = entry.media.totalUnits;
      if (total == null ||
          total <= 2 ||
          entry.progress == 0 ||
          !entry.canStep ||
          _isStopped(entry, today)) {
        continue;
      }
      final left = total - entry.progress;
      if (left > 2) continue;
      final told = memory.nearlyDone[entry.mediaId];
      if (told != null && told.left == left && _isResting(told.day, today)) {
        continue;
      }
      if (best == null ||
          left < best.left ||
          left == best.left && entry.updatedAt > best.entry.updatedAt) {
        best = NearlyDoneMoment(entry, left: left);
      }
    }
    return best;
  }

  static StoppedMoment? _stopped(
    List<MediaListEntry> open,
    int today,
    ListMomentMemory memory,
  ) {
    if (memory.ignored >= maxIgnored) return null;
    // The one left last is the easiest to pick up again.
    final entry = MediaListQuery.latest([
      for (final entry in open)
        if (entry.progress > 0 &&
            entry.canStep &&
            _isStopped(entry, today) &&
            _hasRested(memory.stopped[entry.mediaId], today))
          entry,
    ]);
    return entry == null ? null : StoppedMoment(entry);
  }

  static LastTitleMoment? _lastTitle(
    List<MediaListEntry> entries,
    List<MediaListEntry> open,
    DateTime now,
    ListMomentMemory memory,
  ) {
    if (open.length != 1 ||
        !_hasRested(memory.lastTitle, ListMomentMemory.dayOf(now))) {
      return null;
    }
    final next = PlannedSuggestions.rank(entries, now: now).firstOrNull;
    if (next == null) return null;
    return LastTitleMoment(
      planned: MediaListQuery.entriesForStatus(
        entries,
        MediaListStatus.planning,
      ).length,
      next: next.media,
    );
  }

  static bool _isOpen(MediaListEntry entry) =>
      entry.status == MediaListStatus.current ||
      entry.status == MediaListStatus.repeating;

  /// Without a date of its last change, nothing is known.
  static bool _isStopped(MediaListEntry entry, int today) =>
      entry.updatedAt > 0 &&
      today -
              ListMomentMemory.dayOf(
                DateTime.fromMillisecondsSinceEpoch(entry.updatedAt * 1000),
              ) >=
          stoppedDays;

  static bool _hasRested(int? day, int today) =>
      day == null || today - day >= restDays;

  static bool _isResting(int day, int today) =>
      today - day < nearlyDoneRestDays;

  /// [memory] once [moment] was read on [now].
  static ListMomentMemory remember(
    ListMoment moment,
    ListMomentMemory memory,
    DateTime now,
  ) {
    final today = ListMomentMemory.dayOf(now);
    return switch (moment) {
      LastMonthMoment() => memory.copyWith(
        month: ListMomentMemory.monthOf(now),
      ),
      AnniversaryMoment() => memory.copyWith(anniversary: today),
      LastTitleMoment() => memory.copyWith(lastTitle: today),
      StoppedMoment(:final entry) => memory.copyWith(
        stopped: {
          for (final MapEntry(:key, :value) in memory.stopped.entries)
            if (!_hasRested(value, today)) key: value,
          entry.mediaId: today,
        },
        ignored: memory.ignored + 1,
      ),
      NearlyDoneMoment(:final entry, :final left) => memory.copyWith(
        nearlyDone: {
          for (final MapEntry(:key, :value) in memory.nearlyDone.entries)
            if (_isResting(value.day, today)) key: value,
          entry.mediaId: (left: left, day: today),
        },
      ),
      RoundNumberMoment() => memory,
    };
  }
}
