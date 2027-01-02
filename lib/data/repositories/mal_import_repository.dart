import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:anix/data/repositories/mal_favorites_matcher.dart';
import 'package:anix/data/repositories/rate_limit_retry.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/mal_import_service.dart';
import 'package:anix/data/services/mal_parsing.dart';
import 'package:anix/data/services/mal_xml_writer.dart';
import 'package:anix/data/services/queries/mal_import_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/chunks.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// Imports a MyAnimeList profile (lists and favourites) into AniList:
/// preview first, then batched, cancellable, rate-limit-aware mutations.
class MalImportRepository {
  MalImportRepository({
    required AniListGraphqlService graphqlService,
    MalImportService? malService,
    this.batchDelay = const Duration(milliseconds: 650),
  }) : _graphql = graphqlService,
       _malService = malService ?? MalImportService(),
       _ownsMalService = malService == null,
       _favoritesMatcher = MalFavoritesMatcher(graphqlService);

  static const int _lookupChunkSize = 50;
  static const int _lookupPagesPerRequest = 4;
  static const int _mutationBatchSize = 10;

  /// From these sizes on, reading or writing a file takes long enough to
  /// drop frames on a modest phone (a zipped file is ten times bigger).
  static const int _heavyFileBytes = 16 * 1024;
  static const int _heavyListLength = 100;

  final AniListGraphqlService _graphql;
  final MalImportService _malService;
  final bool _ownsMalService;
  final MalFavoritesMatcher _favoritesMatcher;
  final Duration batchDelay;

  void close() {
    if (_ownsMalService) {
      _malService.close();
    }
  }

  /// Reads a MyAnimeList export file.
  Future<MalXmlParseResult> readXml(Uint8List bytes) async =>
      bytes.length < _heavyFileBytes
      ? MalParsing.parseXmlBytes(bytes)
      : await Isolate.run(() => MalParsing.parseXmlBytes(bytes));

  /// [entries] as a MyAnimeList export file, for AniList's site importer.
  Future<({String fileName, Uint8List bytes})> writeXml({
    required String username,
    required MediaType type,
    required List<MalListEntry> entries,
    required bool useFallbackDates,
  }) async {
    Uint8List build() => MalXmlWriter.buildBytes(
      username: username,
      type: type,
      entries: entries,
      useFallbackDates: useFallbackDates,
    );
    return (
      fileName: MalXmlWriter.fileName(username, type),
      bytes: entries.length < _heavyListLength
          ? build()
          : await Isolate.run(build),
    );
  }

  Future<MalProfilePreview> fetchMalProfilePreview(
    String rawInput, {
    void Function(MalImportStep step)? onStatus,
    bool Function()? isCancelled,
  }) async {
    final cancelled = isCancelled ?? () => false;
    final username = MalParsing.extractUsername(rawInput);
    if (username == null) {
      throw const MalImportException(MalImportErrorCode.invalidUsername);
    }

    var animeEntries = const <MalListEntry>[];
    var mangaEntries = const <MalListEntry>[];
    var animeUnavailable = false;
    var mangaUnavailable = false;
    var favorites = const <MalFavoriteItem>[];
    Object? favoritesError;

    onStatus?.call(
      MalImportStep(
        MalImportStepKind.fetchingList,
        mediaType: MediaType.anime,
        username: username,
      ),
    );
    try {
      animeEntries = await _malService.fetchPublicList(
        username,
        MediaType.anime,
        onPageFetched: (count) => onStatus?.call(
          MalImportStep(
            MalImportStepKind.fetchingListCount,
            mediaType: MediaType.anime,
            count: count,
          ),
        ),
        isCancelled: cancelled,
      );
    } on MalPrivateOrNotFoundException {
      animeUnavailable = true;
    }

    if (cancelled()) {
      return MalProfilePreview(
        username: username,
        animeEntries: animeEntries,
        mangaEntries: mangaEntries,
        favorites: favorites,
        animeUnavailable: animeUnavailable,
        mangaUnavailable: mangaUnavailable,
      );
    }

    onStatus?.call(
      MalImportStep(
        MalImportStepKind.fetchingList,
        mediaType: MediaType.manga,
        username: username,
      ),
    );
    try {
      mangaEntries = await _malService.fetchPublicList(
        username,
        MediaType.manga,
        onPageFetched: (count) => onStatus?.call(
          MalImportStep(
            MalImportStepKind.fetchingListCount,
            mediaType: MediaType.manga,
            count: count,
          ),
        ),
        isCancelled: cancelled,
      );
    } on MalPrivateOrNotFoundException {
      mangaUnavailable = true;
    }

    if (cancelled()) {
      return MalProfilePreview(
        username: username,
        animeEntries: animeEntries,
        mangaEntries: mangaEntries,
        favorites: favorites,
        animeUnavailable: animeUnavailable,
        mangaUnavailable: mangaUnavailable,
      );
    }

    onStatus?.call(
      MalImportStep(MalImportStepKind.fetchingFavorites, username: username),
    );
    try {
      favorites = await _malService.fetchPublicFavorites(username);
    } catch (e) {
      favoritesError = e;
    }

    if (animeUnavailable &&
        mangaUnavailable &&
        (favoritesError != null || favorites.isEmpty)) {
      throw MalImportException(
        MalImportErrorCode.nothingAccessible,
        detail: username,
      );
    }

    if (favorites.isNotEmpty && !cancelled()) {
      onStatus?.call(const MalImportStep(MalImportStepKind.matchingFavorites));
      try {
        favorites = await matchAndCheckFavorites(
          favorites,
          isCancelled: cancelled,
        );
      } on AniListException catch (e) {
        if (e.statusCode == 401) rethrow;
        favoritesError = e;
      }
    }

    return MalProfilePreview(
      username: username,
      animeEntries: animeEntries,
      mangaEntries: mangaEntries,
      favorites: favorites,
      animeUnavailable: animeUnavailable,
      mangaUnavailable: mangaUnavailable,
      favoritesError: favoritesError,
    );
  }

  Future<List<MalFavoriteItem>> matchAndCheckFavorites(
    List<MalFavoriteItem> items, {
    bool Function()? isCancelled,
  }) => _favoritesMatcher.matchAndCheck(items, isCancelled: isCancelled);

  Future<MalImportSummary> importToAniList({
    required String username,
    List<MalListEntry> listEntries = const [],
    List<MalFavoriteItem> favoritesToImport = const [],
    bool overwriteExisting = false,
    bool useFallbackDates = true,
    required void Function(MalImportProgress) onProgress,
    required bool Function() isCancelled,
  }) async {
    final favorites = favoritesToImport
        .where((f) => f.isToImport)
        .toList(growable: false);

    final totalCount = listEntries.length + favorites.length;
    var processed = 0;
    var importedLists = 0;
    var importedFavorites = 0;
    var skipped = 0;
    final notFoundTitles = <String>[];
    final failedTitles = <String>[];
    final sentFavorites = <MalFavoriteItem>{};

    void emitProgress(MalImportStep phase) {
      onProgress(
        MalImportProgress(
          phase: phase,
          processed: processed,
          total: totalCount,
          imported: importedLists + importedFavorites,
          skipped: skipped,
          notFound: notFoundTitles.length,
          failed: failedTitles.length,
        ),
      );
    }

    MalImportSummary buildSummary({bool cancelled = false, Object? error}) =>
        MalImportSummary(
          importedListEntries: importedLists,
          importedFavorites: importedFavorites,
          skipped: skipped,
          notFoundTitles: List.unmodifiable(notFoundTitles),
          failedTitles: List.unmodifiable(failedTitles),
          sentFavorites: sentFavorites,
          cancelled: cancelled,
          error: error,
        );

    Future<Map<String, dynamic>> send(GraphqlRequest request) =>
        runWithRateLimitRetry(
          () => _graphql.query(
            request.document,
            variables: request.variables,
            forceRefresh: true,
            maxWait: Duration.zero,
          ),
          isCancelled: isCancelled,
          onRateLimitWait: (seconds) => emitProgress(
            MalImportStep(MalImportStepKind.waitingRateLimit, count: seconds),
          ),
        );

    /// Saves [items] in batches. The items of a batch AniList refuses are
    /// saved one by one, so a bad one never blocks the others; [stillMissing]
    /// tells which were not saved after all, [onRefused] hears of each one
    /// AniList said no to. Returns false when cancelled.
    Future<bool> saveAll<T>(
      List<T> items, {
      required GraphqlRequest Function(List<T> batch) request,
      required String Function(T item) titleOf,
      required void Function(int count) onSaved,
      required MalImportStepKind step,
      MediaType? mediaType,
      Future<List<T>> Function(List<T> batch)? stillMissing,
      void Function(T item)? onRefused,
    }) async {
      void emitCount() => emitProgress(
        MalImportStep(
          step,
          mediaType: mediaType,
          count: processed,
          total: totalCount,
        ),
      );

      final batches = items.chunks(_mutationBatchSize);
      for (final (i, batch) in batches.indexed) {
        if (i > 0 && !await waitCancellable(batchDelay, isCancelled)) {
          return false;
        }
        if (isCancelled()) return false;
        emitCount();
        try {
          await send(request(batch));
          onSaved(batch.length);
          processed += batch.length;
        } on AniListException catch (e) {
          // Signed out or out of quota, AniList did nothing of it. Of a batch it
          // refuses for another reason, some may have gone through.
          if (e.statusCode == 401 || e.statusCode == 429) {
            batch.forEach(onRefused ?? (_) {});
          }
          if (e.statusCode == 401 || isCancelled()) rethrow;
          final missing = await stillMissing?.call(batch) ?? batch;
          onSaved(batch.length - missing.length);
          processed += batch.length - missing.length;
          for (final item in missing) {
            if (isCancelled()) return false;
            try {
              await send(request([item]));
              onSaved(1);
            } on AniListException catch (e) {
              // Without an answer of its own it may have gone through.
              if (e.statusCode case final status? when status < 500) {
                onRefused?.call(item);
              }
              if (e.statusCode == 401 || isCancelled()) rethrow;
              failedTitles.add(titleOf(item));
            }
            processed++;
            emitCount();
          }
        }
        emitCount();
      }
      return true;
    }

    try {
      for (final mediaType in MediaType.values) {
        final typedEntries = listEntries
            .where((e) => e.type == mediaType)
            .toList();
        if (typedEntries.isEmpty) continue;
        if (isCancelled()) return buildSummary(cancelled: true);

        var existingMediaIds = const <int>{};
        final malToAniList = <int, int>{};

        if (!overwriteExisting || typedEntries.length > _lookupChunkSize) {
          emitProgress(
            MalImportStep(MalImportStepKind.checkingList, mediaType: mediaType),
          );
          final data = await send((
            document: MalImportQueries.userListIndex,
            variables: {'userName': username, 'type': mediaType.apiValue},
          ));
          final existing = [
            for (final list
                in data.object('MediaListCollection').objects('lists'))
              ...list.objects('entries'),
          ];
          existingMediaIds = {
            for (final entry in existing) entry.integer('mediaId'),
          };
          for (final entry in existing) {
            final idMal = entry.object('media').integerOrNull('idMal');
            if (idMal != null) malToAniList[idMal] = entry.integer('mediaId');
          }
        }

        bool isListed(MalListEntry entry) =>
            !overwriteExisting &&
            existingMediaIds.contains(malToAniList[entry.malId]);

        final missingMalIds = {
          for (final entry in typedEntries)
            if (!malToAniList.containsKey(entry.malId)) entry.malId,
        }.toList();

        if (missingMalIds.isNotEmpty) {
          if (isCancelled()) return buildSummary(cancelled: true);
          emitProgress(
            MalImportStep(
              MalImportStepKind.mappingIds,
              mediaType: mediaType,
              count: missingMalIds.length,
            ),
          );
          final groups = missingMalIds
              .chunks(_lookupChunkSize)
              .chunks(_lookupPagesPerRequest);
          for (final group in groups) {
            if (isCancelled()) return buildSummary(cancelled: true);
            final data = await send(
              MalImportQueries.mediaIdsByMalIdGroups(group, mediaType),
            );
            for (var page = 0; page < group.length; page++) {
              for (final media in data.object('p$page').objects('media')) {
                malToAniList[media.integer('idMal')] = media.integer('id');
              }
            }
          }
        }

        final toSave = <({MalListEntry entry, int mediaId})>[];
        for (final entry in typedEntries) {
          final mediaId = malToAniList[entry.malId] ?? 0;
          if (mediaId <= 0) {
            notFoundTitles.add(entry.title);
            processed++;
          } else if (isListed(entry)) {
            skipped++;
            processed++;
          } else {
            toSave.add((entry: entry, mediaId: mediaId));
          }
        }
        emitProgress(
          MalImportStep(MalImportStepKind.importingList, mediaType: mediaType),
        );
        final finished = await saveAll(
          toSave,
          request: (batch) => MalImportQueries.saveListEntries(
            batch,
            useFallbackDates: useFallbackDates,
          ),
          titleOf: (item) => item.entry.title,
          onSaved: (count) => importedLists += count,
          step: MalImportStepKind.importingListCount,
          mediaType: mediaType,
        );
        if (!finished) return buildSummary(cancelled: true);
      }

      final finished = await saveAll(
        favorites,
        request: (batch) {
          sentFavorites.addAll(batch);
          return MalImportQueries.toggleFavourites(batch);
        },
        titleOf: (item) => item.aniListName ?? item.name,
        onSaved: (count) => importedFavorites += count,
        step: MalImportStepKind.importingFavoritesCount,
        // Toggling one that went through would remove it again.
        stillMissing: (batch) async {
          final favourited = await _favoritesMatcher.viewerFavouriteIds(
            isCancelled: isCancelled,
          );
          final missing = [
            for (final item in batch)
              if (!favourited[item.category]!.contains(item.aniListId)) item,
          ];
          // Cancelled halfway, the reading says nothing of the rest.
          if (!isCancelled()) sentFavorites.removeAll(missing);
          return missing;
        },
        onRefused: sentFavorites.remove,
      );
      return buildSummary(cancelled: !finished);
    } catch (e) {
      return isCancelled()
          ? buildSummary(cancelled: true)
          : buildSummary(error: e);
    } finally {
      if (importedLists > 0 || sentFavorites.isNotEmpty) {
        _graphql.invalidateCache();
      }
    }
  }
}
