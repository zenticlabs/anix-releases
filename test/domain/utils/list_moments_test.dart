import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/list_moment_memory.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/list_moments.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

final _now = DateTime(2026, 1, 20, 9);

int _daysAgo(int days) =>
    _now.subtract(Duration(days: days)).millisecondsSinceEpoch ~/ 1000;

MediaListEntry _watching(
  int id, {
  int progress = 4,
  int episodes = 13,
  int days = 1,
}) => sampleEntry(
  id: id,
  progress: progress,
  episodes: episodes,
).copyWith(updatedAt: _daysAgo(days));

MediaListEntry _finished(int id, FuzzyDate date, {double score = 9}) =>
    sampleEntry(
      id: id,
      progress: 13,
      score: score,
      status: MediaListStatus.completed,
    ).copyWith(completedAt: date);

ListMoment? _pick(
  List<MediaListEntry> entries, {
  MediaType type = MediaType.anime,
  DateTime? now,
  ListMomentMemory memory = const ListMomentMemory(),
}) => ListMoments.pick(
  entries,
  type: type,
  now: now ?? _now,
  memory: memory,
  lovedFrom: 9,
);

void main() {
  test('an ordinary day has nothing to say', () {
    expect(_pick([_watching(1), _watching(2, days: 3)]), isNull);
  });

  test('round numbers: every hundred, then every five hundred', () {
    expect(ListMoments.nextGoal(0), 100);
    expect(ListMoments.nextGoal(100), 200);
    expect(ListMoments.nextGoal(999), 1000);
    expect(ListMoments.nextGoal(1000), 1500);
    expect(ListMoments.nextGoal(4990), 5000);

    final entries = [_watching(1, progress: 90, episodes: 200)];
    final moment = _pick(entries)! as RoundNumberMoment;
    expect((moment.goal, moment.left), (100, 10));
    expect(_pick([_watching(1, progress: 89, episodes: 200)]), isNull);

    RoundNumberMoment after(int progress) =>
        ListMoments.follow(moment, [_watching(1, progress: progress)])!
            as RoundNumberMoment;
    expect(after(99).isReached, isFalse);
    // Past it, it stays reached until the list opens again.
    expect(after(101).isReached, isTrue);
    expect(after(98).left, 2);
  });

  test('one that is nearly done, unless the list opens with it', () {
    final near = _watching(2, progress: 12, days: 5);
    expect(_pick([near, _watching(1, days: 9)]), isNull);
    final moment = _pick([near, _watching(1)])! as NearlyDoneMoment;
    expect((moment.entry.id, moment.left, moment.isOver), (2, 1, false));

    final done = near.copyWith(progress: 13, status: MediaListStatus.completed);
    expect(ListMoments.follow(moment, [done])!.isOver, isTrue);
    expect(ListMoments.follow(moment, [near])!.isOver, isFalse);
    final dropped = near.copyWith(status: MediaListStatus.dropped);
    expect(ListMoments.follow(moment, [dropped]), isNull);
  });

  test('a nearly done title rests for a week, or until it goes on', () {
    final near = _watching(2, progress: 11, days: 5);
    final entries = [near, _watching(1)];
    final moment = _pick(entries)! as NearlyDoneMoment;
    expect(moment.left, 2);

    // As it is kept on the device.
    final memory = ListMomentMemory.fromPairs(
      ListMoments.remember(moment, const ListMomentMemory(), _now).toPairs(),
    );
    expect(_pick(entries, memory: memory), isNull);
    final goneOn = [near.copyWith(progress: 12), _watching(1)];
    expect((_pick(goneOn, memory: memory)! as NearlyDoneMoment).left, 1);
    final later = _now.add(
      const Duration(days: ListMoments.nearlyDoneRestDays),
    );
    expect(_pick(entries, memory: memory, now: later), isA<NearlyDoneMoment>());

    // Another one takes its turn.
    final other = _watching(3, progress: 12, days: 6);
    final next = _pick([...entries, other], memory: memory)!;
    expect((next as NearlyDoneMoment).entry.id, 3);
  });

  test('a stopped title rests after it was brought up', () {
    final entries = [_watching(1), _watching(2, days: 70)];
    final moment = _pick(entries)! as StoppedMoment;
    expect(moment.entry.id, 2);
    expect(_pick([_watching(1), _watching(2, days: 50)]), isNull);

    var memory = ListMoments.remember(moment, const ListMomentMemory(), _now);
    expect(_pick(entries, memory: memory), isNull);
    final later = _now.add(const Duration(days: ListMoments.restDays));
    expect(
      _pick(
        [_watching(1, days: -89), _watching(2, days: 70)],
        now: later,
        memory: memory,
      ),
      isA<StoppedMoment>(),
    );

    // The third one ignored in a row is the last.
    memory = const ListMomentMemory(ignored: ListMoments.maxIgnored);
    expect(_pick(entries, memory: memory), isNull);

    final back = ListMoments.follow(moment, [
      entries.last.copyWith(progress: 5),
    ]);
    expect(back!.isOver, isTrue);
  });

  test('last month is told once, in the first week', () {
    final entries = [
      _finished(1, const FuzzyDate(year: 2025, month: 12, day: 3), score: 7),
      _finished(2, const FuzzyDate(year: 2025, month: 12, day: 9), score: 8),
      _finished(3, const FuzzyDate(year: 2025, month: 11, day: 9)),
    ];
    final first = DateTime(2026, 1, 7);
    final moment = _pick(entries, now: first)! as LastMonthMoment;
    expect((moment.titles, moment.best.id), (2, 502));
    expect(moment.month, DateTime(2025, 12));
    expect(_pick(entries, now: DateTime(2026, 1, 8)), isNull);
    final memory = ListMoments.remember(
      moment,
      const ListMomentMemory(),
      first,
    );
    expect(_pick(entries, now: first, memory: memory), isNull);
  });

  test('the anniversary of the best loved, up to some days late', () {
    final entries = [
      _finished(1, const FuzzyDate(year: 2024, month: 1, day: 15)),
      _finished(2, const FuzzyDate(year: 2023, month: 1, day: 20), score: 10),
      _finished(3, const FuzzyDate(year: 2022, month: 1, day: 20), score: 8),
      _finished(4, const FuzzyDate(year: 2022, month: 1), score: 10),
    ];
    final moment = _pick(entries)! as AnniversaryMoment;
    expect((moment.entry.id, moment.years), (2, 3));
    expect(_pick(entries, now: DateTime(2026, 1, 14)), isNull);
    expect(_pick(entries, now: DateTime(2026, 1, 27)), isNull);
    final memory = ListMoments.remember(moment, const ListMomentMemory(), _now);
    expect(_pick(entries, memory: memory), isNull);

    // On New Year's Eve, seen in January.
    final eve = [_finished(1, const FuzzyDate(year: 2024, month: 12, day: 31))];
    final late = _pick(eve, now: DateTime(2026, 1, 2))! as AnniversaryMoment;
    expect(late.years, 1);
  });

  test('a single title left, with others planned', () {
    final planned = sampleEntry(
      id: 9,
      progress: 0,
      status: MediaListStatus.planning,
    );
    expect(_pick([_watching(1)]), isNull);
    final moment = _pick([_watching(1), planned])! as LastTitleMoment;
    expect((moment.planned, moment.next.id), (1, 509));
    expect(_pick([_watching(1), _watching(2), planned]), isNull);
  });

  test('manga only has its round numbers', () {
    final manga = sampleEntry(
      type: MediaType.manga,
      episodes: null,
      chapters: 400,
      progress: 195,
    );
    final moment = _pick([manga], type: MediaType.manga)! as RoundNumberMoment;
    expect((moment.goal, moment.type), (200, MediaType.manga));
    expect(
      _pick([
        manga.copyWith(progress: 399, updatedAt: _daysAgo(90)),
        manga.copyWith(progress: 13, mediaId: 7),
      ], type: MediaType.manga),
      isNull,
    );
  });

  test('what was said survives a restart, and nonsense does no harm', () {
    const memory = ListMomentMemory(
      month: 24312,
      anniversary: 20000,
      lastTitle: 20001,
      stopped: {502: 20002},
      ignored: 2,
    );
    final read = ListMomentMemory.fromPairs([...memory.toPairs(), 'x', 'a:b']);
    expect(read.toPairs(), memory.toPairs());
  });
}
