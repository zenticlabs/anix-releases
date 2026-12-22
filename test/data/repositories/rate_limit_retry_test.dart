import 'package:anix/data/repositories/rate_limit_retry.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('retries after a 429, reporting the wait each second', () async {
    var calls = 0;
    final waits = <int>[];
    final result = await runWithRateLimitRetry(
      () async {
        calls++;
        if (calls == 1) {
          throw const AniListException(
            AniListErrorCode.rateLimited,
            statusCode: 429,
            retryAfterSeconds: 0,
          );
        }
        return 'ok';
      },
      isCancelled: () => false,
      onRateLimitWait: waits.add,
    );

    expect(result, 'ok');
    expect(calls, 2);
    expect(waits, [1]);
  });

  test('rethrows other errors and gives up when cancelled', () async {
    await expectLater(
      runWithRateLimitRetry<void>(
        () async => throw const AniListException(
          AniListErrorCode.http,
          statusCode: 500,
        ),
        isCancelled: () => false,
      ),
      throwsA(isA<AniListException>()),
    );

    var calls = 0;
    await expectLater(
      runWithRateLimitRetry<void>(() async {
        calls++;
        throw const AniListException(
          AniListErrorCode.rateLimited,
          statusCode: 429,
        );
      }, isCancelled: () => true),
      throwsA(isA<AniListException>()),
    );
    expect(calls, 1);
  });

  test('waitCancellable stops early when cancelled', () async {
    expect(await waitCancellable(Duration.zero, () => false), isTrue);
    expect(
      await waitCancellable(const Duration(seconds: 5), () => true),
      isFalse,
    );
  });
}
