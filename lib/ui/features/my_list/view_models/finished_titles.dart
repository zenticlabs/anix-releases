import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/list_edits.dart';
import 'package:flutter/foundation.dart';

/// The titles with every episode marked that are still being watched
/// ([MediaListEntry.isLeftFinished]): offered to be completed together, never
/// completed without asking.
mixin FinishedTitles on ListEdits {
  @protected
  ListPreferencesRepository? get listPreferences;

  /// Entries the user chose to leave as they are; null until they are read.
  Set<int>? _kept;

  bool _isCompleting = false;

  /// The titles picked are being saved.
  bool get isCompleting => _isCompleting;

  @protected
  Future<void> restoreKept() async {
    final saved = await listPreferences?.loadKeptWatching() ?? const <int>{};
    _kept = {...saved, ...?_kept};
    notifyListeners();
  }

  /// [type]'s finished titles the user hasn't chosen to leave.
  List<MediaListEntry> finishedIn(MediaType type) {
    final kept = _kept;
    if (kept == null) return const [];
    return [
      for (final entry in entriesFor(type))
        if (entry.isLeftFinished && !kept.contains(entry.id)) entry,
    ];
  }

  /// Leaves [entries] in Watching, never to be offered again.
  void keepWatching(Iterable<MediaListEntry> entries) {
    final kept = {...?_kept, for (final entry in entries) entry.id};
    if (kept.length == _kept?.length) return;
    _kept = kept;
    unawaited(listPreferences?.saveKeptWatching(kept));
    notifyListeners();
  }

  /// Completes [entries] and returns them as they were, for
  /// [undoCompletion]. Those that changed meanwhile are left alone. When
  /// AniList refuses some (the error is thrown), the ones before stay saved.
  Future<List<MediaListEntry>> completeTitles(
    List<MediaListEntry> entries,
  ) async {
    requireSignIn();
    if (_isCompleting || entries.isEmpty) return const [];
    _isCompleting = true;
    notifyListeners();
    try {
      await freshList(entries.first.media.type);
      final before = [
        for (final entry in entries)
          if (findEntry(entry.mediaId) case final now? when now.isLeftFinished)
            now,
      ];
      await _move(before, MediaListStatus.completed);
      return before;
    } finally {
      _isCompleting = false;
      notifyListeners();
    }
  }

  /// Puts back what [completeTitles] returned.
  Future<void> undoCompletion(List<MediaListEntry> before) async {
    requireSignIn();
    await _move(before, MediaListStatus.current);
  }

  /// The finish date is not known, and today's would be wrong: titles without
  /// one stay without it, the others keep theirs.
  Future<void> _move(
    List<MediaListEntry> entries,
    MediaListStatus status,
  ) async {
    const size = MediaRepository.moveBatch;
    for (final dated in const [false, true]) {
      final ids = [
        for (final entry in entries)
          if (entry.completedAt.isEmpty != dated) entry.id,
      ];
      for (var i = 0; i < ids.length; i += size) {
        upsertAllLocal(
          await mediaRepository.moveEntries(
            ids.skip(i).take(size).toList(),
            status: status,
            completedAt: dated ? null : FuzzyDate.empty,
          ),
        );
      }
    }
  }
}
