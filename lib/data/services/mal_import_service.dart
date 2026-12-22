import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anix/data/services/mal_parsing.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:http/http.dart' as http;

class MalImportService {
  MalImportService({
    http.Client? client,
    this.pageDelay = const Duration(milliseconds: 350),
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  static const String _userAgent = 'AniX/1.0';
  static const int _malPageSize = 300;
  static const int _maxPages = 50;

  final http.Client _client;
  final bool _ownsClient;
  final Duration pageDelay;

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// See [MalParsing.extractUsername].
  static String? extractUsername(String raw) => MalParsing.extractUsername(raw);

  /// See [MalParsing.flipMalName].
  static String flipMalName(String raw) => MalParsing.flipMalName(raw);

  /// See [MalParsing.parseXmlBytes].
  static MalXmlParseResult parseXmlBytes(Uint8List bytes) =>
      MalParsing.parseXmlBytes(bytes);

  Future<List<MalListEntry>> fetchPublicList(
    String username,
    MediaType type, {
    void Function(int fetched)? onPageFetched,
    bool Function()? isCancelled,
  }) async {
    final endpointSegment = type == MediaType.anime ? 'animelist' : 'mangalist';
    final encodedUser = Uri.encodeComponent(username);
    final entriesById = <int, MalListEntry>{};

    for (var page = 0; page < _maxPages; page++) {
      if (isCancelled != null && isCancelled()) {
        break;
      }

      final offset = page * _malPageSize;
      final uri = Uri.parse(
        'https://myanimelist.net/$endpointSegment/$encodedUser/load.json'
        '?offset=$offset&status=7',
      );

      final http.Response response;
      try {
        response = await _client
            .get(
              uri,
              headers: const {
                HttpHeaders.userAgentHeader: _userAgent,
                HttpHeaders.acceptHeader: 'application/json',
              },
            )
            .timeout(const Duration(seconds: 20));
      } on SocketException {
        throw const MalImportException(MalImportErrorCode.offline);
      } on TimeoutException {
        throw const MalImportException(MalImportErrorCode.timeout);
      }

      if (response.statusCode == 400 || response.statusCode == 404) {
        throw const MalPrivateOrNotFoundException(
          MalImportErrorCode.privateOrNotFound,
        );
      }
      if (response.statusCode == 429) {
        throw const MalImportException(MalImportErrorCode.rateLimited);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw MalImportException(
          MalImportErrorCode.http,
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        throw const MalImportException(MalImportErrorCode.unexpectedResponse);
      }

      if (decoded is! List) {
        throw const MalPrivateOrNotFoundException(
          MalImportErrorCode.privateList,
        );
      }

      for (final raw in decoded.whereType<Map<String, dynamic>>()) {
        final malId = type == MediaType.anime
            ? MalParsing.asInt(raw['anime_id'])
            : MalParsing.asInt(raw['manga_id']);
        if (malId <= 0) continue;

        final rawTitle = type == MediaType.anime
            ? MalParsing.asTrimmedString(raw['anime_title'])
            : MalParsing.asTrimmedString(raw['manga_title']);
        final title = rawTitle ?? 'MAL #$malId';

        final rawStatus = MalParsing.asInt(raw['status'], fallback: 1);
        final isRepeating = type == MediaType.anime
            ? MalParsing.asInt(raw['is_rewatching']) == 1
            : MalParsing.asInt(raw['is_rereading']) == 1;
        final mappedStatus = isRepeating
            ? MediaListStatus.repeating
            : MalParsing.mapMalStatusCode(rawStatus);

        final progress = type == MediaType.anime
            ? MalParsing.asInt(raw['num_watched_episodes'])
            : MalParsing.asInt(raw['num_read_chapters']);
        final progressVolumes = type == MediaType.manga
            ? MalParsing.asInt(raw['num_read_volumes'])
            : null;
        final score = MalParsing.asInt(raw['score']).clamp(0, 10);
        final notes =
            MalParsing.asTrimmedString(raw['notes']) ??
            MalParsing.asTrimmedString(raw['tags']);

        final startedAt = MalParsing.parseMalLoadJsonDate(
          MalParsing.asTrimmedString(raw['start_date_string']),
        );
        final completedAt = MalParsing.parseMalLoadJsonDate(
          MalParsing.asTrimmedString(raw['finish_date_string']),
        );
        final fallbackStart = MalParsing.fromUnixTimestamp(raw['created_at']);
        final fallbackFinish = mappedStatus == MediaListStatus.completed
            ? MalParsing.fromUnixTimestamp(raw['updated_at'])
            : null;

        entriesById[malId] = MalListEntry(
          malId: malId,
          type: type,
          title: title,
          status: mappedStatus,
          progress: progress < 0 ? 0 : progress,
          progressVolumes: progressVolumes != null && progressVolumes > 0
              ? progressVolumes
              : null,
          score: score,
          notes: notes,
          startedAt: startedAt,
          completedAt: completedAt,
          fallbackStartedAt: fallbackStart,
          fallbackCompletedAt: fallbackFinish,
        );
      }

      onPageFetched?.call(entriesById.length);

      if (decoded.length < _malPageSize) {
        break;
      }

      if (pageDelay > Duration.zero) {
        await Future<void>.delayed(pageDelay);
      }
    }

    return entriesById.values.toList(growable: false);
  }

  static bool _hasWafChallenge(http.Response response) {
    if (response.statusCode == 202 ||
        response.statusCode == 403 ||
        response.statusCode == 503) {
      return true;
    }
    final body = response.body;
    return body.contains('awsWaf') ||
        body.contains('gokuProps') ||
        body.contains('challenge-platform');
  }

  Future<List<MalFavoriteItem>> fetchPublicFavorites(String username) async {
    final encodedUser = Uri.encodeComponent(username);
    final profileUri = Uri.parse(
      'https://myanimelist.net/profile/$encodedUser',
    );

    try {
      // Only a plain User-Agent: a browser's Accept header makes MyAnimeList's
      // firewall (AWS WAF) answer with a challenge page.
      final response = await _client
          .get(
            profileUri,
            headers: const {HttpHeaders.userAgentHeader: _userAgent},
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 404) {
        throw const MalPrivateOrNotFoundException(
          MalImportErrorCode.profileNotFound,
        );
      }

      if (!_hasWafChallenge(response) &&
          response.statusCode >= 200 &&
          response.statusCode < 300) {
        return MalParsing.parseFavoritesHtml(response.body);
      }
    } on MalPrivateOrNotFoundException {
      rethrow;
    } catch (_) {
      // Jikan, below, is the fallback.
    }

    return _fetchFavoritesViaJikan(encodedUser);
  }

  Future<List<MalFavoriteItem>> _fetchFavoritesViaJikan(
    String encodedUser,
  ) async {
    final jikanUri = Uri.parse(
      'https://api.jikan.moe/v4/users/$encodedUser/favorites',
    );

    final http.Response response;
    try {
      response = await _client
          .get(
            jikanUri,
            headers: const {
              HttpHeaders.userAgentHeader: _userAgent,
              HttpHeaders.acceptHeader: 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const MalImportException(MalImportErrorCode.offline);
    } on TimeoutException {
      throw const MalImportException(MalImportErrorCode.timeout);
    }

    if (response.statusCode == 404) {
      throw const MalPrivateOrNotFoundException(
        MalImportErrorCode.favoritesUnavailable,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MalImportException(
        MalImportErrorCode.favoritesHttp,
        statusCode: response.statusCode,
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw const MalImportException(MalImportErrorCode.unexpectedResponse);
    }

    final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
    if (data is! Map<String, dynamic>) {
      return const [];
    }

    return MalParsing.parseJikanFavoritesJson(data);
  }
}
