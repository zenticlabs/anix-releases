import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:anix/domain/models/app_update.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/l10n/app_localizations.dart';

/// User-facing text for an error a ViewModel or repository produced.
///
/// ViewModels store the caught error object (`Object? error`); views show
/// `context.l10n.errorText(vm.error!)`. Unknown errors get a generic message,
/// never `toString()` output.
extension ErrorText on AppLocalizations {
  String errorText(Object error) => switch (error) {
    AniListException() => _aniList(error),
    MalImportException() => _malImport(error),
    AniXForumException() => switch (error.code) {
      AniXForumErrorCode.offline => errorOffline,
      AniXForumErrorCode.unavailable => aniXErrorUnavailable,
      AniXForumErrorCode.notFound => aniXErrorNotFound,
      AniXForumErrorCode.limit => aniXErrorLimit,
      AniXForumErrorCode.tooFast => aniXErrorTooFast,
      AniXForumErrorCode.tooLong => aniXErrorTooLong,
      AniXForumErrorCode.banned => aniXErrorBanned,
      AniXForumErrorCode.locked => aniXErrorLocked,
      AniXForumErrorCode.notOpen => aniXErrorNotOpen,
      AniXForumErrorCode.keyNotSaved => aniXErrorKey,
      AniXForumErrorCode.moderator => aniXTeamOnly,
      AniXForumErrorCode.codeExpired => aniXErrorCode,
    },
    AppUpdateException() => switch (error.code) {
      AppUpdateErrorCode.offline => errorOffline,
      AppUpdateErrorCode.downloadFailed => updateErrorDownload,
      AppUpdateErrorCode.corruptDownload => updateErrorCorrupt,
    },
    _ => errorUnexpected,
  };

  String? errorTextOrNull(Object? error) =>
      error == null ? null : errorText(error);

  String _aniList(AniListException e) {
    final status = e.statusCode ?? 0;
    final detail = e.detail ?? '';
    return switch (e.code) {
      AniListErrorCode.rateLimited => errorRateLimited(
        e.retryAfterSeconds ?? 60,
      ),
      AniListErrorCode.offline => errorOffline,
      AniListErrorCode.timeout => errorTimeout,
      AniListErrorCode.unreachable => errorUnreachable,
      AniListErrorCode.sessionExpired => errorSessionExpired,
      AniListErrorCode.unexpectedResponse => errorUnexpectedResponse(status),
      AniListErrorCode.http => errorHttp(status),
      AniListErrorCode.emptyData => errorEmptyData,
      AniListErrorCode.api =>
        detail.isEmpty ? errorApiGeneric : errorApi(detail),
      AniListErrorCode.emailNotVerified => errorEmailNotVerified,
      AniListErrorCode.postingTooFast => errorPostingTooFast,
      AniListErrorCode.secureStorageFailed => errorSecureStorage,
      AniListErrorCode.signOutFailed => errorSignOut,
      AniListErrorCode.invalidToken => errorInvalidToken,
      AniListErrorCode.tokenAuthFailed => errorTokenAuth,
      AniListErrorCode.invalidAccount => errorInvalidAccount,
      AniListErrorCode.signInRequired => errorSignInRequired,
      AniListErrorCode.authBrowserFailed => errorAuthBrowser,
      AniListErrorCode.authInvalidResponse => errorAuthInvalidResponse,
      AniListErrorCode.authDenied => errorAuthDenied(detail),
      AniListErrorCode.saveEntryFailed => errorSaveEntry,
      AniListErrorCode.entryChanged => errorEntryChanged,
      AniListErrorCode.removeEntryFailed => errorRemoveEntry,
      AniListErrorCode.mediaNotFound => errorMediaNotFound,
      AniListErrorCode.requestFailed => errorRequestFailed,
      AniListErrorCode.userNotFound => errorUserNotFound(detail),
      AniListErrorCode.followFailed => errorFollow,
      AniListErrorCode.statusEmpty => errorStatusEmpty,
      AniListErrorCode.statusTooShort => errorStatusTooShort(
        detail.isEmpty ? '5' : detail,
      ),
      AniListErrorCode.statusPostFailed => errorStatusPost,
      AniListErrorCode.deleteActivityFailed => errorDeleteActivity,
      AniListErrorCode.likeActivityFailed => errorLikeActivity,
      AniListErrorCode.subscribeFailed => errorSubscribe,
      AniListErrorCode.followThreadFailed => errorFollowThread,
      AniListErrorCode.replyEmpty => errorReplyEmpty,
      AniListErrorCode.replyPostFailed => errorReplyPost,
      AniListErrorCode.deleteReplyFailed => errorDeleteReply,
      AniListErrorCode.likeReplyFailed => errorLikeReply,
      AniListErrorCode.characterNotFound => errorCharacterNotFound,
      AniListErrorCode.staffNotFound => errorStaffNotFound,
      AniListErrorCode.threadNotFound => errorThreadNotFound,
      AniListErrorCode.activityNotFound => errorActivityNotFound,
    };
  }

  String _malImport(MalImportException e) {
    final status = e.statusCode ?? 0;
    return switch (e.code) {
      MalImportErrorCode.emptyXml => malErrorEmptyXml,
      MalImportErrorCode.gzipFailed => malErrorGzip,
      MalImportErrorCode.invalidXml => malErrorInvalidXml,
      MalImportErrorCode.unrecognizedXml => malErrorUnrecognizedXml,
      MalImportErrorCode.noXmlEntries => malErrorNoXmlEntries,
      MalImportErrorCode.offline => malErrorOffline,
      MalImportErrorCode.timeout => malErrorTimeout,
      MalImportErrorCode.privateOrNotFound => malErrorPrivateOrNotFound,
      MalImportErrorCode.privateList => malErrorPrivateList,
      MalImportErrorCode.profileNotFound => malErrorProfileNotFound,
      MalImportErrorCode.rateLimited => malErrorRateLimited,
      MalImportErrorCode.http => malErrorHttp(status),
      MalImportErrorCode.unexpectedResponse => malErrorUnexpectedResponse,
      MalImportErrorCode.favoritesUnavailable => malErrorFavoritesUnavailable,
      MalImportErrorCode.favoritesHttp => malErrorFavoritesHttp(status),
      MalImportErrorCode.invalidUsername => malErrorInvalidUsername,
      MalImportErrorCode.nothingAccessible => malErrorNothingAccessible(
        e.detail ?? '',
      ),
      MalImportErrorCode.nothingSelected => malErrorNothingSelected,
    };
  }
}
