/// Why an AniList call failed. Views turn it into text with
/// `context.l10n.errorText(error)` (`lib/ui/core/l10n/error_text.dart`).
enum AniListErrorCode {
  rateLimited,
  offline,
  timeout,
  unreachable,
  sessionExpired,
  unexpectedResponse,
  http,
  emptyData,

  /// AniList rejected the request; `detail` holds its (English) message.
  api,
  emailNotVerified,
  postingTooFast,
  secureStorageFailed,
  signOutFailed,
  invalidToken,
  tokenAuthFailed,
  invalidAccount,
  signInRequired,
  authBrowserFailed,
  authInvalidResponse,

  /// The user cancelled or denied the login; `detail` holds AniList's reason.
  authDenied,
  saveEntryFailed,

  /// The entry being edited was not as the list has it: nothing was saved.
  entryChanged,
  removeEntryFailed,
  mediaNotFound,
  requestFailed,

  /// `detail` holds the username that was looked up.
  userNotFound,
  followFailed,
  statusEmpty,

  /// `detail` holds the minimum length.
  statusTooShort,
  statusPostFailed,
  deleteActivityFailed,
  likeActivityFailed,
  subscribeFailed,
  followThreadFailed,
  replyEmpty,
  replyPostFailed,
  deleteReplyFailed,
  likeReplyFailed,
  characterNotFound,
  staffNotFound,
  threadNotFound,
  activityNotFound,
}

class AniListException implements Exception {
  const AniListException(
    this.code, {
    this.detail,
    this.statusCode,
    this.retryAfterSeconds,
  });

  final AniListErrorCode code;

  /// Extra data for the message (see [AniListErrorCode]); never shown alone.
  final String? detail;
  final int? statusCode;
  final int? retryAfterSeconds;

  @override
  String toString() =>
      'AniListException(${code.name}${detail == null ? '' : ': $detail'})';
}
