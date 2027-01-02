import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// Paces AniList requests so the app stays under the per-minute limit.
///
/// AniList answers a request over the limit with 429 and then refuses every
/// request for about a minute, so it is much cheaper to wait a little than to
/// fire a burst. What it counts (measured on the API, Dec 2026):
/// - points, not HTTP requests: every top-level field of a document costs one
///   ([costOf]), so aliasing several reads into one request saves nothing,
///   while connections nested in a field are free;
/// - in a fixed window: it opens with the first request and the whole quota
///   comes back [window] later.
///
/// The limit comes from the `X-RateLimit-Limit` header (30/min while AniList
/// is degraded, 90 normally), and `X-RateLimit-Remaining` accounts for
/// requests this process did not see, such as those of a previous launch.
class AniListRateLimiter {
  AniListRateLimiter({
    DateTime Function()? now,
    Future<void> Function(Duration)? sleep,
    this.window = const Duration(seconds: 61),
  }) : _now = now ?? DateTime.now,
       _sleep = sleep ?? Future<void>.delayed;

  final DateTime Function() _now;
  final Future<void> Function(Duration) _sleep;

  /// AniList's minute plus a second of margin: its window opens when the
  /// first request arrives, slightly after it was sent.
  final Duration window;

  /// Points kept free: another app using the same account shares the quota.
  static const int spareSlots = 4;

  /// Most requests on the wire at once. AniList also limits bursts: on
  /// device, seven requests sent together at startup got a 429 (no
  /// `Retry-After`) while most of the minute's quota was still free.
  static const int maxConcurrent = 3;

  int _limit = 30;
  DateTime? _windowStart;
  int _used = 0;
  int _active = 0;
  final Queue<Completer<void>> _waiting = Queue();

  int _sleeping = 0;
  final ValueNotifier<DateTime?> _waitingUntil = ValueNotifier(null);

  /// When the requests waiting for quota go out; null when none waits.
  ValueListenable<DateTime?> get waitingUntil => _waitingUntil;

  /// Points [document] costs: its number of top-level fields.
  static int costOf(String document) {
    var braces = 0;
    var parens = 0;
    var fields = 0;
    for (final char in document.codeUnits) {
      switch (char) {
        case 0x28: // (
          parens++;
        case 0x29: // )
          parens--;
        case 0x7B when parens == 0: // {
          if (braces == 1) fields++;
          braces++;
        case 0x7D when parens == 0: // }
          braces--;
      }
    }
    return math.max(1, fields);
  }

  void _roll() {
    final start = _windowStart;
    if (start != null && !_now().isBefore(start.add(window))) {
      _windowStart = null;
      _used = 0;
    }
  }

  int get _budget => math.max(1, _limit - spareSlots);

  /// Points left in the current window before requests start to wait.
  int get freeSlots {
    _roll();
    return math.max(0, _budget - _used);
  }

  /// Whether a new request would wait for a place on the wire, or others are
  /// already waiting for quota.
  bool get isSaturated =>
      _active >= maxConcurrent || _waiting.isNotEmpty || _sleeping > 0;

  /// How long a request costing [cost] points has to wait to fit. One that
  /// costs more than the whole budget goes out alone in a fresh window.
  Duration delayForNextRequest([int cost = 1]) {
    _roll();
    final start = _windowStart;
    if (start == null || _used + cost <= _budget) return Duration.zero;
    return start.add(window).difference(_now());
  }

  Future<void> _enter() {
    if (_active < maxConcurrent) {
      _active++;
      return Future<void>.value();
    }
    final turn = Completer<void>();
    _waiting.add(turn);
    return turn.future;
  }

  /// Hands the place of a request to the next waiting one. Call it once the
  /// response (or failure) of an [acquire]d request is in.
  void exit() {
    if (_waiting.isNotEmpty) {
      _waiting.removeFirst().complete();
    } else if (_active > 0) {
      _active--;
    }
  }

  /// Waits until fewer than [maxConcurrent] requests are on the wire and
  /// [cost] points fit, and records them: pair it with [exit]. Returns the
  /// window they count in, for [recordResponse]; null, taking nothing, when
  /// the wait for points would exceed [maxWait].
  ///
  /// The place comes first, so each request sees what the answers before it
  /// told about the quota; one that has to wait for points gives it back, so
  /// it doesn't hold up those that would rather give up.
  Future<DateTime?> acquire({required Duration maxWait, int cost = 1}) async {
    while (true) {
      await _enter();
      final delay = delayForNextRequest(cost);
      if (delay == Duration.zero) break;
      exit();
      if (delay > maxWait) return null;
      _sleeping++;
      _waitingUntil.value = _now().add(delay);
      try {
        await _sleep(delay);
      } finally {
        if (--_sleeping == 0) _waitingUntil.value = null;
      }
    }
    _used += cost;
    return _windowStart ??= _now();
  }

  /// Gives back the points of a request that never reached AniList (no
  /// connection), so failures while offline don't use up the quota and
  /// surface as rate-limit errors.
  void release([int cost = 1]) => _used = math.max(0, _used - cost);

  /// Syncs with the server's view of the current window; what was left in an
  /// earlier one ([sentIn]) says nothing of it. Only ever raises the count: a
  /// lower one may just be an older response arriving late.
  void recordResponse({required DateTime sentIn, int? limit, int? remaining}) {
    if (limit != null && limit > 0) _limit = limit;
    if (remaining == null) return;
    _roll();
    if (sentIn != _windowStart) return;
    final serverUsed = _limit - remaining;
    if (serverUsed <= _used) return;
    _used = serverUsed;
  }
}
