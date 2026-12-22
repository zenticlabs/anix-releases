/// Cancellable waits and 429 retry for long AniList jobs (MAL import).
library;

import 'package:anix/domain/models/anilist_exception.dart';

/// Waits [duration] in short slices; returns false as soon as [isCancelled]
/// turns true.
Future<bool> waitCancellable(
  Duration duration,
  bool Function() isCancelled,
) async {
  if (duration <= Duration.zero) return !isCancelled();
  const step = Duration(milliseconds: 200);
  var remaining = duration;
  while (remaining > Duration.zero) {
    if (isCancelled()) return false;
    final slice = remaining < step ? remaining : step;
    await Future<void>.delayed(slice);
    remaining -= slice;
  }
  return !isCancelled();
}

/// Runs [action], waiting out AniList 429 responses (Retry-After + 1 s,
/// reporting each second to [onRateLimitWait]) up to [maxRetries] times.
/// Cancellation while waiting rethrows the 429. [action] queries with
/// `maxWait: Duration.zero`, so waits happen here, visible and cancellable.
Future<T> runWithRateLimitRetry<T>(
  Future<T> Function() action, {
  required bool Function() isCancelled,
  void Function(int remainingSeconds)? onRateLimitWait,
  int maxRetries = 3,
}) async {
  for (var attempt = 0; attempt <= maxRetries; attempt++) {
    try {
      return await action();
    } on AniListException catch (e) {
      if (e.statusCode != 429 || attempt == maxRetries) {
        rethrow;
      }
      final waitSeconds = (e.retryAfterSeconds ?? 30) + 1;
      for (var sec = waitSeconds; sec > 0; sec--) {
        if (isCancelled()) rethrow;
        onRateLimitWait?.call(sec);
        final keepGoing = await waitCancellable(
          const Duration(seconds: 1),
          isCancelled,
        );
        if (!keepGoing) rethrow;
      }
    }
  }
  throw const AniListException(AniListErrorCode.requestFailed);
}
