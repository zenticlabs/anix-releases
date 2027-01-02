import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:anix/data/services/anilist_rate_limiter.dart';
import 'package:anix/data/services/json_decoding.dart';
import 'package:anix/data/services/saved_response_store.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class _CacheEntry {
  const _CacheEntry(this.data, this.expiresAt, {required this.isPublic});
  final Map<String, dynamic> data;
  final DateTime expiresAt;
  final bool isPublic;
}

/// An answer's `data` and, to be saved, the whole body it came in.
typedef _Answer = ({Map<String, dynamic> data, Uint8List body});

class _InFlight {
  const _InFlight(this.answer, {required this.isPublic});
  final Future<_Answer> answer;
  final bool isPublic;
}

class AniListGraphqlService {
  AniListGraphqlService({
    http.Client? client,
    AniListRateLimiter? rateLimiter,
    SavedResponseStore? savedResponses,
  }) : _client = client ?? http.Client(),
       _rateLimiter = rateLimiter ?? AniListRateLimiter(),
       _saved = savedResponses;

  /// Longest a request waits for the rate-limit quota to come back before
  /// failing with [AniListErrorCode.rateLimited]: a whole window, so screens
  /// show their loader a little longer instead of an error.
  static const Duration maxRateLimitWait = Duration(seconds: 65);

  /// Wait before retrying a 429 from AniList's burst limit (no `Retry-After`).
  static const Duration burstRetryDelay = Duration(seconds: 1);

  static final Uri _endpoint = Uri.parse('https://graphql.anilist.co');
  static const int _maxCacheEntries = 80;
  final http.Client _client;
  final AniListRateLimiter _rateLimiter;

  /// Where [readSaved] looks; null keeps nothing between launches.
  final SavedResponseStore? _saved;

  /// The document behind each key asked of [readSaved]: their next answers
  /// are saved too.
  final Map<String, String> _savedDocuments = {};
  final Map<String, _CacheEntry> _cache = {};

  /// The read on its way for each key. Only the one listed here may be cached
  /// when it arrives: dropping it means its answer is already outdated.
  final Map<String, _InFlight> _inFlight = {};
  DateTime? _rateLimitedUntil;
  String _sessionToken = '';

  /// The signed-in user's AniList token, kept in sync by `AuthRepository`
  /// (null/empty for guests). Every [query] sends it unless an explicit
  /// `accessToken` is given, so repositories never handle tokens themselves.
  set sessionToken(String? token) => _sessionToken = token?.trim() ?? '';

  /// Tells one account's session from another's.
  int get session => _sessionToken.hashCode;

  bool get hasSessionToken => _sessionToken.isNotEmpty;

  /// Drops cached reads after a mutation. Catalogue data (`publicData`
  /// queries) doesn't depend on the viewer, so it stays.
  void invalidateCache() {
    _cache.removeWhere((_, entry) => !entry.isPublic);
    _inFlight.removeWhere((_, read) => !read.isPublic);
  }

  /// Drops one cached read of the current account, a `publicData` one too.
  void dropCached(
    String document, {
    Map<String, dynamic> variables = const {},
  }) {
    final key = _keyOf(_sessionToken, document, variables);
    _cache.remove(key);
    _inFlight.remove(key);
  }

  /// Drops every cached read, catalogue data included: an account setting
  /// changed what AniList answers with (title language, names).
  void resetCache() {
    _cache.clear();
    _inFlight.clear();
  }

  void close() => _client.close();

  String _keyOf(String token, String document, Map<String, dynamic> variables) {
    final canonicalVars = jsonEncode(_canonicalize(variables));
    return '$token::$document::$canonicalVars';
  }

  /// The answer this read got last, maybe in an earlier launch, without
  /// asking AniList; null when none is saved. From here on every [query] with
  /// the same [document] and [variables] saves its answer. Show it only until
  /// the fresh one arrives.
  Future<Map<String, dynamic>?> readSaved(
    String document, {
    Map<String, dynamic> variables = const {},
  }) async {
    final store = _saved;
    if (store == null) return null;
    final key = _keyOf(_sessionToken, document, variables);
    _savedDocuments[key] = document;
    return store.read(key);
  }

  /// Applies a mutation to the saved answers of [document], so the next
  /// launch doesn't open with what was there before it.
  Future<void> updateSaved(String document, SavedResponseEdit edit) async {
    for (final saved in _savedDocuments.entries.toList()) {
      if (saved.value == document) await _saved?.update(saved.key, edit);
    }
  }

  /// Forgets every saved answer: the account changed.
  Future<void> clearSaved() async {
    _savedDocuments.clear();
    await _saved?.clear();
  }

  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final sortedKeys = value.keys.map((k) => k.toString()).toList()..sort();
      return <String, Object?>{
        for (final k in sortedKeys) k: _canonicalize(value[k]),
      };
    }
    if (value is List) {
      return value.map(_canonicalize).toList();
    }
    return value;
  }

  void _extendRateLimitCooldown(Duration duration) {
    final candidate = DateTime.now().add(duration);
    final current = _rateLimitedUntil;
    if (current == null || candidate.isAfter(current)) {
      _rateLimitedUntil = candidate;
    }
  }

  void _clearExpiredCooldown() {
    final current = _rateLimitedUntil;
    if (current != null && !DateTime.now().isBefore(current)) {
      _rateLimitedUntil = null;
    }
  }

  /// When requests waiting for AniList's quota go out; null when none waits.
  ValueListenable<DateTime?> get waitingUntil => _rateLimiter.waitingUntil;

  /// Free slots a [query] marked `optional` leaves for everything else.
  static const int optionalReserve = 10;

  /// Whether an optional request (e.g. typing suggestions) may go out now
  /// without making other requests wait: no cooldown, no queue, and
  /// [optionalReserve] slots still free once it has gone.
  bool get hasSpareCapacity {
    final cooldown = _rateLimitedUntil;
    if (cooldown != null && cooldown.isAfter(DateTime.now())) return false;
    return !_rateLimiter.isSaturated &&
        _rateLimiter.freeSlots > optionalReserve;
  }

  /// Sends [document], or returns a cached answer younger than [cacheTtl].
  ///
  /// [publicData] marks catalogue reads with no viewer fields, which survive
  /// [invalidateCache]. [maxWait] caps the wait for rate-limit quota.
  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic> variables = const {},
    String? accessToken,
    Duration? cacheTtl,
    bool forceRefresh = false,
    bool optional = false,
    bool publicData = false,
    Duration maxWait = maxRateLimitWait,
  }) async {
    final tokenTrimmed = accessToken?.trim() ?? _sessionToken;
    final isMutation = document.trimLeft().startsWith('mutation');
    final cacheKey = _keyOf(tokenTrimmed, document, variables);

    if (!isMutation && cacheTtl != null && !forceRefresh) {
      final cached = _cache[cacheKey];
      if (cached != null) {
        if (DateTime.now().isBefore(cached.expiresAt)) {
          // Refresh insertion order for LRU eviction.
          _cache.remove(cacheKey);
          _cache[cacheKey] = cached;
          return cached.data;
        }
        _cache.remove(cacheKey);
      }
    }

    if (!isMutation && !forceRefresh) {
      final existing = _inFlight[cacheKey];
      if (existing != null) return (await existing.answer).data;
    }

    if (optional && !hasSpareCapacity) {
      throw const AniListException(AniListErrorCode.rateLimited);
    }

    final answer = _executeQuery(
      document,
      variables: variables,
      accessToken: tokenTrimmed,
      maxWait: maxWait,
      isMutation: isMutation,
    );
    if (isMutation) return (await answer).data;

    final read = _InFlight(answer, isPublic: publicData);
    _inFlight[cacheKey] = read;
    bool isCurrent() => identical(_inFlight[cacheKey], read);
    try {
      final (:data, :body) = await answer;
      if (isCurrent() && _savedDocuments.containsKey(cacheKey)) {
        unawaited(_saved?.write(cacheKey, body));
      }
      if (isCurrent() && cacheTtl != null) {
        final now = DateTime.now();
        _cache.removeWhere((_, entry) => !now.isBefore(entry.expiresAt));
        if (!_cache.containsKey(cacheKey) &&
            _cache.length >= _maxCacheEntries) {
          _cache.remove(_cache.keys.first);
        }
        _cache[cacheKey] = _CacheEntry(
          data,
          now.add(cacheTtl),
          isPublic: publicData,
        );
      }
      return data;
    } finally {
      if (isCurrent()) _inFlight.remove(cacheKey);
    }
  }

  Future<_Answer> _executeQuery(
    String document, {
    required Map<String, dynamic> variables,
    required String accessToken,
    required Duration maxWait,
    bool isMutation = false,
    bool allowRateLimitRetry = true,
    bool allowTransientRetry = true,
  }) async {
    final cooldownUntil = _rateLimitedUntil;
    if (cooldownUntil != null) {
      final remaining = cooldownUntil.difference(DateTime.now());
      if (remaining > Duration.zero) {
        if (remaining <= const Duration(seconds: 5)) {
          await Future<void>.delayed(remaining);
        } else {
          final secs = remaining.inSeconds.clamp(1, 60);
          throw AniListException(
            AniListErrorCode.rateLimited,
            statusCode: 429,
            retryAfterSeconds: secs,
          );
        }
      }
      _clearExpiredCooldown();
    }

    final cost = AniListRateLimiter.costOf(document);
    final sentIn = await _rateLimiter.acquire(maxWait: maxWait, cost: cost);
    if (sentIn == null) {
      throw AniListException(
        AniListErrorCode.rateLimited,
        statusCode: 429,
        retryAfterSeconds: _rateLimiter
            .delayForNextRequest(cost)
            .inSeconds
            .clamp(1, 60),
      );
    }
    final http.Response response;
    try {
      response = await _send(document, variables, accessToken, cost);
    } finally {
      _rateLimiter.exit();
    }

    _rateLimiter.recordResponse(
      sentIn: sentIn,
      limit: int.tryParse(response.headers['x-ratelimit-limit'] ?? ''),
      remaining: int.tryParse(response.headers['x-ratelimit-remaining'] ?? ''),
    );

    if (response.statusCode == 429) {
      // A 429 without Retry-After comes from AniList's burst limit (too many
      // requests at once, not the minute quota): it clears within a second
      // and locks nothing out, so it is retried shortly instead of starting
      // an app-wide cooldown that would fail every screen for a minute.
      final retryAfter = int.tryParse(response.headers['retry-after'] ?? '');
      final retrySeconds = (retryAfter ?? burstRetryDelay.inSeconds).clamp(
        1,
        60,
      );
      if (retryAfter != null) {
        _extendRateLimitCooldown(Duration(seconds: retrySeconds));
      }
      if (allowRateLimitRetry && retrySeconds <= 5) {
        await Future<void>.delayed(Duration(seconds: retrySeconds));
        _clearExpiredCooldown();
        return _executeQuery(
          document,
          variables: variables,
          accessToken: accessToken,
          maxWait: maxWait,
          isMutation: isMutation,
          allowRateLimitRetry: false,
          allowTransientRetry: allowTransientRetry,
        );
      }
      throw AniListException(
        AniListErrorCode.rateLimited,
        statusCode: 429,
        retryAfterSeconds: retrySeconds,
      );
    }

    if (!isMutation &&
        allowTransientRetry &&
        (response.statusCode == 502 ||
            response.statusCode == 503 ||
            response.statusCode == 504)) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return _executeQuery(
        document,
        variables: variables,
        accessToken: accessToken,
        maxWait: maxWait,
        isMutation: isMutation,
        allowRateLimitRetry: allowRateLimitRetry,
        allowTransientRetry: false,
      );
    }

    if (response.statusCode == 401) {
      throw const AniListException(
        AniListErrorCode.sessionExpired,
        statusCode: 401,
      );
    }

    final Map<String, dynamic> decoded;
    try {
      decoded = await decodeJsonObject(response.bodyBytes);
    } catch (_) {
      throw AniListException(
        AniListErrorCode.unexpectedResponse,
        statusCode: response.statusCode,
      );
    }

    final rawErrors = decoded['errors'];
    if (rawErrors is List && rawErrors.isNotEmpty) {
      final first = rawErrors.first;
      throw first is Map<String, dynamic>
          ? _apiError(first, response.statusCode)
          : AniListException(
              AniListErrorCode.api,
              statusCode: response.statusCode,
            );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AniListException(
        AniListErrorCode.http,
        statusCode: response.statusCode,
      );
    }

    final rawData = decoded['data'];
    if (rawData is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.emptyData);
    }
    return (data: rawData, body: response.bodyBytes);
  }

  /// Posts the request, whose [cost] in rate-limit points is already taken.
  Future<http.Response> _send(
    String document,
    Map<String, dynamic> variables,
    String accessToken,
    int cost,
  ) async {
    final headers = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.acceptHeader: 'application/json',
    };
    if (accessToken.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $accessToken';
    }

    try {
      return await _client
          .post(
            _endpoint,
            headers: headers,
            body: jsonEncode({'query': document, 'variables': variables}),
          )
          .timeout(const Duration(seconds: 20));
    } on SocketException {
      // The request never left the device: AniList didn't count it.
      _rateLimiter.release(cost);
      throw const AniListException(AniListErrorCode.offline);
    } on TimeoutException {
      throw const AniListException(AniListErrorCode.timeout);
    } catch (_) {
      throw const AniListException(AniListErrorCode.unreachable);
    }
  }

  static AniListException _apiError(
    Map<String, dynamic> firstError,
    int statusCode,
  ) {
    AniListException error(AniListErrorCode code, [String? detail]) =>
        AniListException(code, detail: detail, statusCode: statusCode);
    final rawMessage = firstError['message'];
    final baseMessage = rawMessage is String && rawMessage.trim().isNotEmpty
        ? rawMessage.trim()
        : null;
    final validation = firstError['validation'];
    if (validation is! Map) return error(AniListErrorCode.api, baseMessage);

    final details = <String>[];
    for (final value in validation.values) {
      if (value is List) {
        for (final entry in value) {
          final text = entry?.toString().trim();
          if (text != null && text.isNotEmpty) details.add(text);
        }
      } else {
        final text = value?.toString().trim();
        if (text != null && text.isNotEmpty) details.add(text);
      }
    }

    if (details.isEmpty) return error(AniListErrorCode.api, baseMessage);
    final joined = details.join(' ');
    final lower = joined.toLowerCase();
    final minMatch = RegExp(r'at least (\d+) characters').firstMatch(lower);
    if (minMatch != null) {
      return error(AniListErrorCode.statusTooShort, minMatch.group(1));
    }
    if (lower.contains('min') && lower.contains('character')) {
      return error(AniListErrorCode.statusTooShort, '5');
    }
    if (lower.contains('verify') || lower.contains('email')) {
      return error(AniListErrorCode.emailNotVerified);
    }
    if (lower.contains('too many') ||
        lower.contains('wait') ||
        lower.contains('flood') ||
        lower.contains('rate')) {
      return error(AniListErrorCode.postingTooFast);
    }
    return error(AniListErrorCode.api, joined);
  }
}
