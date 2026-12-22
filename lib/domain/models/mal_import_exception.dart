/// Why a MyAnimeList import step failed. Views turn it into text with
/// `context.l10n.errorText(error)`.
enum MalImportErrorCode {
  emptyXml,
  gzipFailed,
  invalidXml,
  unrecognizedXml,
  noXmlEntries,
  offline,
  timeout,
  privateOrNotFound,
  privateList,
  profileNotFound,
  rateLimited,
  http,
  unexpectedResponse,
  favoritesUnavailable,
  favoritesHttp,
  invalidUsername,

  /// `detail` holds the MAL username.
  nothingAccessible,
  nothingSelected,
}

class MalImportException implements Exception {
  const MalImportException(this.code, {this.detail, this.statusCode});

  final MalImportErrorCode code;
  final String? detail;
  final int? statusCode;

  @override
  String toString() =>
      'MalImportException(${code.name}${detail == null ? '' : ': $detail'})';
}

class MalPrivateOrNotFoundException extends MalImportException {
  const MalPrivateOrNotFoundException(super.code);
}
