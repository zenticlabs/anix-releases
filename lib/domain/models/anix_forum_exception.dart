/// Why AniX's own forum refused something. Views turn it into text with
/// `context.l10n.errorText(error)`.
enum AniXForumErrorCode {
  offline,

  /// The server failed, or answered what the app doesn't know.
  unavailable,

  /// Deleted, or not for this person to see.
  notFound,

  /// Too much sent today, or waiting for approval.
  limit,
  tooFast,
  tooLong,
  banned,
  locked,

  /// Not published yet, or refused.
  notOpen,

  /// The phone couldn't keep the key that opens what the person writes.
  keyNotSaved,

  /// Only for people: this phone speaks for AniX.
  moderator,

  /// The code of the QR is wrong, old or already used.
  codeExpired,
}

class AniXForumException implements Exception {
  const AniXForumException(this.code);

  final AniXForumErrorCode code;

  /// From the server's codes (`server/src/fail.ts`).
  factory AniXForumException.fromServer(Object? error) =>
      AniXForumException(switch (error) {
        'not_found' => AniXForumErrorCode.notFound,
        'limit' => AniXForumErrorCode.limit,
        'too_fast' => AniXForumErrorCode.tooFast,
        'too_long' => AniXForumErrorCode.tooLong,
        'banned' => AniXForumErrorCode.banned,
        'locked' => AniXForumErrorCode.locked,
        'not_open' => AniXForumErrorCode.notOpen,
        'moderator' => AniXForumErrorCode.moderator,
        _ => AniXForumErrorCode.unavailable,
      });

  @override
  String toString() => 'AniXForumException(${code.name})';
}
