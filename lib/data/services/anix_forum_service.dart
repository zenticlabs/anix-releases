import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:http/http.dart' as http;

/// The only way to the server of AniX's own forum (`server/`). It is not
/// AniList: outside its request budget, and never given its token.
class AniXForumService {
  AniXForumService({
    http.Client? client,
    this._address = AppConfig.aniXForumUrl,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String _address;

  static const Duration _timeout = Duration(seconds: 15);

  /// Whether this build knows where the forum is.
  bool get isAvailable => _address.isNotEmpty;

  /// Answers [method] on [path]; [key] is this phone's, for what is the
  /// person's own.
  Future<Map<String, dynamic>> send(
    String method,
    String path, {
    String? key,
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, Uri.parse('$_address/v1/$path'));
    if (key != null) request.headers['authorization'] = 'Bearer $key';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.bodyBytes = utf8.encode(jsonEncode(body));
    }
    final int status;
    final Object? answer;
    try {
      final response = await http.Response.fromStream(
        await _client.send(request).timeout(_timeout),
      ).timeout(_timeout);
      status = response.statusCode;
      answer = jsonDecode(utf8.decode(response.bodyBytes));
    } on IOException {
      throw const AniXForumException(AniXForumErrorCode.offline);
    } on TimeoutException {
      throw const AniXForumException(AniXForumErrorCode.offline);
    } on http.ClientException {
      throw const AniXForumException(AniXForumErrorCode.offline);
    } on FormatException {
      throw const AniXForumException(AniXForumErrorCode.unavailable);
    }
    if (answer is! Map<String, dynamic>) {
      throw const AniXForumException(AniXForumErrorCode.unavailable);
    }
    if (status != 200) throw AniXForumException.fromServer(answer['error']);
    return answer;
  }

  void close() => _client.close();
}
