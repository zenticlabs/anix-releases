import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter/foundation.dart';

/// The user's titles in memory and every change to them: shown at once, saved
/// one at a time per title, and kept when a list that was already on its way
/// arrives without them.
mixin ListEdits on ChangeNotifier {
  @protected
  MediaRepository get mediaRepository;

  /// Whether the user is signed in.
  @protected
  bool get canEdit;

  /// Waits for the list of [type], when what shows is from an earlier launch,
  /// and fails with it.
  Future<void> freshList(MediaType type);

  final Map<MediaType, List<MediaListEntry>> _entries = {};
  Map<int, MediaListEntry>? _byMediaId;

  /// The list itself is never changed: an edit puts another in its place, so
  /// what is derived from it can be kept by its identity.
  List<MediaListEntry> entriesFor(MediaType type) => _entries[type] ?? const [];

  void _setEntries(MediaType type, List<MediaListEntry> entries) {
    _entries[type] = entries;
    _byMediaId = null;
  }

  MediaListEntry? findEntry(int mediaId) => (_byMediaId ??= {
    for (final entries in _entries.values)
      for (final entry in entries) entry.mediaId: entry,
  })[mediaId];

  final Map<int, Future<void>> _pendingMediaOps = <int, Future<void>>{};
  final Map<int, int> _localEditEpochs = <int, int>{};
  final Set<int> _deletedDuringLoad = <int>{};

  /// What was edited until now; a list asked for next is told apart from it by
  /// [showFetched]. It may come without what is still being saved.
  @protected
  Map<int, int> startFetch() {
    _deletedDuringLoad.clear();
    return {
      for (final MapEntry(key: id, value: epoch) in _localEditEpochs.entries)
        id: _pendingMediaOps.containsKey(id) ? epoch - 1 : epoch,
    };
  }

  /// Shows a list asked for at [epochSnapshot] ([startFetch]).
  @protected
  void showFetched(
    MediaType type,
    List<MediaListEntry> fetched,
    Map<int, int> epochSnapshot,
  ) => _setEntries(
    type,
    _mergeWithLocalEdits(fetched, entriesFor(type), epochSnapshot),
  );

  /// Shows a list kept from an earlier launch.
  @protected
  void showSaved(MediaType type, List<MediaListEntry> saved) =>
      _setEntries(type, saved);

  /// [fetched] with what changed here since [epochSnapshot] kept on top.
  List<MediaListEntry> _mergeWithLocalEdits(
    List<MediaListEntry> fetched,
    List<MediaListEntry> current,
    Map<int, int> epochSnapshot,
  ) {
    final currentByMediaId = <int, MediaListEntry>{
      for (final item in current) item.mediaId: item,
    };
    final result = <MediaListEntry>[];
    final seenIds = <int>{};

    for (final item in fetched) {
      seenIds.add(item.mediaId);
      final mutated =
          (_localEditEpochs[item.mediaId] ?? 0) !=
          (epochSnapshot[item.mediaId] ?? 0);
      if (!mutated) {
        result.add(item);
      } else if (!_deletedDuringLoad.contains(item.mediaId)) {
        final local = currentByMediaId[item.mediaId];
        if (local != null) result.add(local);
      }
    }

    for (final local in current) {
      if (seenIds.contains(local.mediaId)) continue;
      final mutated =
          (_localEditEpochs[local.mediaId] ?? 0) !=
          (epochSnapshot[local.mediaId] ?? 0);
      if (mutated && !_deletedDuringLoad.contains(local.mediaId)) {
        result.insert(0, local);
      }
    }
    return result;
  }

  Future<T> _serializeMediaOp<T>(int mediaId, Future<T> Function() op) {
    final prev = _pendingMediaOps[mediaId];
    final completer = Completer<void>();
    _pendingMediaOps[mediaId] = completer.future;
    return (() async {
      if (prev != null) {
        try {
          await prev;
        } catch (_) {}
      }
      try {
        return await op();
      } finally {
        if (identical(_pendingMediaOps[mediaId], completer.future)) {
          unawaited(_pendingMediaOps.remove(mediaId));
        }
        completer.complete();
      }
    })();
  }

  @protected
  void requireSignIn() {
    if (!canEdit) {
      throw const AniListException(AniListErrorCode.signInRequired);
    }
  }

  /// Marks one more episode or chapter, finishing the title with its last
  /// one. Returns what that changed, null if the title was left alone for not
  /// being as [entry] any more.
  Future<EntryEdit?> incrementProgress(MediaListEntry entry) =>
      _quickEdit(entry, (current) {
        final total = current.media.totalUnits;
        if (total != null && current.progress >= total) return current;
        final progress = current.progress + 1;
        return current.copyWith(
          progress: progress,
          status: total != null && progress >= total
              ? MediaListStatus.completed
              : switch (current.status) {
                  MediaListStatus.planning ||
                  MediaListStatus.paused ||
                  MediaListStatus.dropped => MediaListStatus.current,
                  final status => status,
                },
        );
      });

  /// Moves a planning/paused/dropped entry to active watching/reading.
  Future<EntryEdit?> startEntry(MediaListEntry entry) => _quickEdit(
    entry,
    (current) => current.copyWith(status: MediaListStatus.current),
  );

  /// Moves [entry] to the list picked for it: all of it is seen once completed,
  /// and seeing it again starts over.
  Future<EntryEdit?> changeStatus(
    MediaListEntry entry,
    MediaListStatus status,
  ) => _quickEdit(
    entry,
    (current) => current.status == status
        ? current
        : current.copyWith(
            status: status,
            progress: switch (status) {
              MediaListStatus.completed => current.media.totalUnits,
              MediaListStatus.repeating
                  when current.status == MediaListStatus.completed =>
                0,
              _ => null,
            },
          ),
    isChosen: true,
  );

  Future<EntryEdit?> changeScore(MediaListEntry entry, double score) =>
      _quickEdit(
        entry,
        (current) =>
            current.score == score ? current : current.copyWith(score: score),
        isChosen: true,
      );

  /// Shows [change] at once and saves it, after the title's other edits; AniList
  /// refusing it (the error is thrown) puts the entry back. Does nothing when
  /// [change] returns the entry it got. What is counted from [entry], as it was
  /// on screen, is left alone (null) if another edit or the fresh list changed
  /// it by then; what was [isChosen] holds all the same.
  Future<EntryEdit?> _quickEdit(
    MediaListEntry entry,
    MediaListEntry Function(MediaListEntry current) change, {
    bool isChosen = false,
  }) async {
    requireSignIn();
    if (identical(change(entry), entry)) {
      return EntryEdit(before: entry, after: entry);
    }
    return _serializeMediaOp(entry.mediaId, () async {
      await freshList(entry.media.type);
      final current = findEntry(entry.mediaId) ?? entry;
      final isAsTapped =
          current.progress == entry.progress && current.status == entry.status;
      if (!isChosen && !isAsTapped) return null;
      final edited = change(current);
      if (identical(edited, current)) {
        return EntryEdit(before: current, after: current);
      }
      upsertLocal(
        edited.copyWith(
          updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        ),
      );
      try {
        final saved = await mediaRepository.saveEntry(
          entryId: current.id,
          mediaId: current.mediaId,
          status: edited.status,
          progress: edited.progress,
          score: edited.score == current.score ? null : edited.score,
        );
        upsertLocal(saved);
        // The rest of what comes back different was changed on the site.
        return EntryEdit(
          before: saved.copyWith(
            status: current.status,
            progress: current.progress,
            score: edited.score == current.score ? null : current.score,
            // AniList changes these with the status and the progress.
            progressVolumes: current.progressVolumes,
            repeat: current.repeat,
            startedAt: current.startedAt,
            completedAt: current.completedAt,
          ),
          after: saved,
        );
      } catch (_) {
        upsertLocal(current);
        rethrow;
      }
    });
  }

  /// Shows [edit] at once and saves it in one request, with only what it
  /// changes. AniList refusing it puts just that back, and throws.
  /// [categories] gives the order of the scores by category.
  Future<MediaListEntry> saveEdit(
    EntryEdit edit, {
    List<String> categories = const [],
  }) async {
    requireSignIn();
    return _serializeMediaOp(edit.before.mediaId, () async {
      await freshList(edit.before.media.type);
      return _saveEdit(edit, categories: categories);
    });
  }

  /// Takes back [taps], the last ones on a title, in one request: of each only
  /// what it changed, and only while the title is as it left it. Null when the
  /// title is gone.
  Future<MediaListEntry?> takeBack(
    int mediaId,
    List<Future<EntryEdit?>> taps,
  ) async {
    requireSignIn();
    return _serializeMediaOp(mediaId, () async {
      // They were saved, or refused, before this one's turn.
      final edits = [
        for (final tap in taps) await tap.catchError((Object _) => null),
      ];
      final current = findEntry(mediaId);
      if (current == null) return null;
      var back = current;
      for (final edit in edits.reversed.nonNulls) {
        if (!edit.isLastWordOn(back)) break;
        back = edit.reversed.applyTo(back);
      }
      final edit = EntryEdit(before: current, after: back);
      return edit.isEmpty ? current : _saveEdit(edit, isUndo: true);
    });
  }

  /// AniList changes the dates, the volumes and the rewatches of a title along
  /// with its status: an undo tells it what they are to be.
  Future<MediaListEntry> _saveEdit(
    EntryEdit edit, {
    List<String> categories = const [],
    bool isUndo = false,
  }) async {
    final mediaId = edit.before.mediaId;
    final current = findEntry(mediaId) ?? edit.before;
    final edited = edit.applyTo(current);
    upsertLocal(
      edited.copyWith(updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000),
    );
    final advanced = edit.advancedScores;
    try {
      final saved = await mediaRepository.saveEntry(
        entryId: current.id,
        mediaId: mediaId,
        status: edited.status,
        progress: edited.progress,
        progressVolumes: isUndo && edited.media.type == MediaType.manga
            ? edited.progressVolumes
            : edit.progressVolumes,
        score: edit.score,
        repeat: isUndo ? edited.repeat : edit.repeat,
        notes: edit.notes,
        isPrivate: edit.isPrivate,
        advancedScores: advanced == null
            ? null
            : [for (final name in categories) advanced[name] ?? 0],
        startedAt: isUndo ? edited.startedAt : edit.startedAt,
        completedAt: isUndo ? edited.completedAt : edit.completedAt,
      );
      upsertLocal(saved);
      return saved;
    } catch (_) {
      upsertLocal(edit.reversed.applyTo(findEntry(mediaId) ?? edited));
      rethrow;
    }
  }

  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    requireSignIn();
    return _serializeMediaOp(mediaId, () async {
      final resolvedEntryId = entryId ?? findEntry(mediaId)?.id;
      final saved = await mediaRepository.saveEntry(
        entryId: resolvedEntryId,
        mediaId: mediaId,
        status: status,
        progress: progress,
        progressVolumes: progressVolumes,
        score: score,
        repeat: repeat,
        notes: notes,
        isPrivate: isPrivate,
        advancedScores: advancedScores,
        startedAt: startedAt,
        completedAt: completedAt,
      );
      upsertLocal(saved);
      return saved;
    });
  }

  Future<void> deleteEntry(MediaListEntry entry) async {
    requireSignIn();
    return _serializeMediaOp(entry.mediaId, () async {
      await mediaRepository.deleteEntry(entryId: entry.id);
      _localEditEpochs[entry.mediaId] =
          (_localEditEpochs[entry.mediaId] ?? 0) + 1;
      _deletedDuringLoad.add(entry.mediaId);
      final type = entry.media.type;
      _setEntries(type, [
        for (final e in entriesFor(type))
          if (e.id != entry.id) e,
      ]);
      notifyListeners();
    });
  }

  /// Shows [entry] in place of its older self, or first.
  @protected
  void upsertLocal(MediaListEntry entry) => upsertAllLocal([entry]);

  @protected
  void upsertAllLocal(List<MediaListEntry> entries) {
    for (final entry in entries) {
      _localEditEpochs[entry.mediaId] =
          (_localEditEpochs[entry.mediaId] ?? 0) + 1;
      _deletedDuringLoad.remove(entry.mediaId);
      final type = entry.media.type;
      final list = entriesFor(type).toList();
      final idx = list.indexWhere((e) => e.mediaId == entry.mediaId);
      if (idx >= 0) {
        // A saved edit comes back without the user's own lists, and AniList
        // leaves out when the next episode airs.
        final known = list[idx];
        final next = known.media.nextAiringEpisode;
        list[idx] = entry.copyWith(
          customLists: entry.customLists.isEmpty ? known.customLists : null,
          media:
              entry.media.nextAiringEpisode == null &&
                  next != null &&
                  next.airingDateTime.isAfter(DateTime.now())
              ? known.media
              : null,
        );
      } else {
        list.insert(0, entry);
      }
      _setEntries(type, list);
    }
    notifyListeners();
  }
}
