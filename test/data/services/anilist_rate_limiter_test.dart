import 'dart:async';

import 'package:anix/data/services/anilist_rate_limiter.dart';
import 'package:anix/data/services/queries/media_queries.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  late List<Duration> sleeps;
  late AniListRateLimiter limiter;

  setUp(() {
    now = DateTime(2026, 12, 13, 12);
    sleeps = [];
    limiter = AniListRateLimiter(
      now: () => now,
      sleep: (d) async {
        sleeps.add(d);
        now = now.add(d);
      },
    );
  });

  Future<void> fire(int count) async {
    for (var i = 0; i < count; i++) {
      await limiter.acquire(maxWait: const Duration(seconds: 65));
      limiter.exit();
    }
  }

  test('lets a burst through up to the limit minus the spare slots', () async {
    await fire(26);
    expect(sleeps, isEmpty);
    expect(limiter.delayForNextRequest(), limiter.window);
  });

  test('the whole quota comes back when the window ends', () async {
    await fire(10);
    now = now.add(const Duration(seconds: 30));
    await fire(16);
    await fire(26);
    expect(sleeps, [limiter.window - const Duration(seconds: 30)]);
    expect(limiter.freeSlots, 0);
  });

  test('costs one point per top-level field', () {
    int cost(String document) => AniListRateLimiter.costOf(document);
    expect(cost('query { ok }'), 1);
    expect(cost(r'query ($o: In = {a: 1}) { A(i: {b: 1}) { id } }'), 1);
    expect(cost('mutation { a: T(id: 1) { id } b: T(id: 2) { id } }'), 2);
    // Measured on the API: nested connections are free, pages aren't.
    expect(cost(MediaQueries.mediaDetailQuery), 1);
    expect(cost(UserQueries.userFullProfileQuery), 1);
    expect(cost(UserQueries.userSocialOverviewQuery), 3);
  });

  test('a request waits until all its points fit', () async {
    await fire(24);
    const wait = Duration(seconds: 65);
    expect(await limiter.acquire(maxWait: wait, cost: 3), isNotNull);
    expect(sleeps, [limiter.window]);
    expect(limiter.freeSlots, 23);
  });

  test('a request over the whole budget goes out alone', () async {
    const wait = Duration(seconds: 65);
    expect(await limiter.acquire(maxWait: wait, cost: 40), isNotNull);
    limiter.exit();
    expect(sleeps, isEmpty);
    await fire(1);
    expect(sleeps, [limiter.window]);
  });

  test('gives up without recording when the wait exceeds maxWait', () async {
    await fire(26);
    final sentIn = await limiter.acquire(maxWait: const Duration(seconds: 20));
    expect(sentIn, isNull);
    expect(sleeps, isEmpty);
  });

  test('follows the limit AniList reports', () async {
    final sentIn = await limiter.acquire(maxWait: Duration.zero);
    limiter.recordResponse(sentIn: sentIn!, limit: 90, remaining: 89);
    await fire(85); // 86 slots, one already used per the server
    expect(sleeps, isEmpty);
  });

  test('counts requests the server saw but this process did not', () async {
    // A previous launch used 20 of the 30 slots a few seconds ago.
    final sentIn = await limiter.acquire(maxWait: Duration.zero);
    limiter.recordResponse(sentIn: sentIn!, limit: 30, remaining: 10);
    await fire(6);
    expect(sleeps, isEmpty);
    expect(limiter.delayForNextRequest(), greaterThan(Duration.zero));
  });

  test('what was left in the last window does not fill the new one', () async {
    await fire(25);
    final late = await limiter.acquire(maxWait: Duration.zero);
    now = now.add(limiter.window);
    await fire(1);
    limiter.recordResponse(sentIn: late!, limit: 30, remaining: 4);
    expect(limiter.freeSlots, 25);

    // Nor does it open one by itself.
    now = now.add(limiter.window);
    limiter.recordResponse(sentIn: late, limit: 30, remaining: 4);
    expect(limiter.freeSlots, 26);

    // The first answer of a launch still tells what an earlier one used.
    final first = await limiter.acquire(maxWait: Duration.zero);
    limiter.recordResponse(sentIn: first!, limit: 30, remaining: 10);
    expect(limiter.freeSlots, 6);
  });

  test('release gives back the slot of a request that never left', () async {
    await fire(26);
    limiter.release();
    expect(limiter.delayForNextRequest(), Duration.zero);
  });

  test('queues requests beyond maxConcurrent until one exits', () async {
    const wait = Duration(seconds: 65);
    for (var i = 0; i < AniListRateLimiter.maxConcurrent; i++) {
      await limiter.acquire(maxWait: wait);
    }
    var queuedIn = false;
    unawaited(limiter.acquire(maxWait: wait).then((_) => queuedIn = true));
    await pumpEventQueue();
    expect(queuedIn, isFalse);

    limiter.exit();
    await pumpEventQueue();
    expect(queuedIn, isTrue);
  });

  test('who waits for points holds no place on the wire', () async {
    final wakeUp = Completer<void>();
    limiter = AniListRateLimiter(now: () => now, sleep: (_) => wakeUp.future);
    await fire(26);
    var sent = 0;
    for (var i = 0; i < 5; i++) {
      unawaited(limiter.acquire(maxWait: limiter.window).then((_) => sent++));
    }
    await pumpEventQueue();
    expect(limiter.isSaturated, isTrue);
    // Answers now instead of queueing behind the five.
    expect(await limiter.acquire(maxWait: Duration.zero), isNull);

    now = now.add(limiter.window);
    wakeUp.complete();
    await pumpEventQueue();
    expect(sent, AniListRateLimiter.maxConcurrent);
    limiter
      ..exit()
      ..exit();
    await pumpEventQueue();
    expect(sent, 5);
    expect(limiter.freeSlots, 21);
  });

  test('waitingUntil tells when the waiting requests go out', () async {
    final seen = <DateTime?>[];
    limiter.waitingUntil.addListener(
      () => seen.add(limiter.waitingUntil.value),
    );
    final start = now;
    await fire(26);
    expect(seen, isEmpty);
    await fire(1);
    expect(seen, [start.add(limiter.window), null]);
  });
}
