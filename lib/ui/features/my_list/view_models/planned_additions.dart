import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/foundation.dart';

/// Titles put on the viewer's Planning from a row that shows them, which can
/// be taken back for a moment. They show at once, before AniList answers.
class PlannedAdditions extends ChangeNotifier with SafeChangeNotifier {
  PlannedAdditions(this._list);

  final MyListViewModel _list;

  /// By media id, while each can be undone.
  final Map<int, Future<MediaListEntry?>> _added = {};
  final Map<int, Timer> _undoTimers = {};
  final Set<int> _leaving = {};

  bool isAdded(int mediaId) => _added.containsKey(mediaId);

  /// Being taken back: still in the list, but no longer shown as in it.
  bool isLeaving(int mediaId) => _leaving.contains(mediaId);

  Iterable<int> get added => _added.keys;
  Iterable<int> get leaving => _leaving;

  Future<void> add(Media media) async {
    final mediaId = media.id;
    if (isAdded(mediaId) ||
        isLeaving(mediaId) ||
        _list.findEntry(mediaId) != null) {
      return;
    }
    final saving = _list.plan(media);
    _added[mediaId] = saving;
    _undoTimers[mediaId] = Timer(ListMoves.undoTime, () async {
      try {
        await saving;
      } catch (_) {
        // Told by the call that saves.
      }
      if (identical(_added[mediaId], saving)) _forget(mediaId);
      notifyListeners();
    });
    notifyListeners();
    MediaListEntry? saved;
    try {
      saved = await saving;
    } finally {
      // Refused, or on a list all along: there is nothing to take back.
      if (saved == null) {
        if (identical(_added[mediaId], saving)) _forget(mediaId);
        notifyListeners();
      }
    }
  }

  void _forget(int mediaId) {
    unawaited(_added.remove(mediaId));
    _undoTimers.remove(mediaId)?.cancel();
  }

  Future<void> undo(int mediaId) async {
    final saving = _added[mediaId];
    if (saving == null) return;
    _forget(mediaId);
    _leaving.add(mediaId);
    notifyListeners();
    try {
      try {
        if (await saving == null) return;
      } catch (_) {
        return;
      }
      final entry = _list.findEntry(mediaId);
      // Changed on another screen meanwhile, it stays.
      if (entry != null &&
          entry.status == MediaListStatus.planning &&
          entry.progress == 0) {
        await _list.deleteEntry(entry);
      }
    } finally {
      _leaving.remove(mediaId);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    for (final timer in _undoTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }
}
