import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/list_moment_memory.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/list_moments.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/foundation.dart';

/// The one thing the list says in place of the line about it. It
/// is chosen when the list opens and stays the same until it opens again.
class ListMomentViewModel extends ChangeNotifier with SafeChangeNotifier {
  ListMomentViewModel(
    this._list, {
    this._preferences,
    this._now = DateTime.now,
  }) {
    unawaited(_restore());
  }

  final MyListViewModel _list;
  final ListPreferencesRepository? _preferences;
  final DateTime Function() _now;

  /// Null until it is read: before that nothing is chosen.
  ListMomentMemory? _memory;

  /// The memory the list opened with: what is read meanwhile stays on screen.
  ListMomentMemory? _openedWith;

  /// What each list opened with, also when that was nothing.
  final Map<MediaType, ListMoment?> _chosen = {};

  /// Chosen over the list as AniList has it, not one saved earlier.
  final Set<MediaType> _fresh = {};
  final Set<Object> _read = {};
  final Set<Object> _shown = {};
  int? _day;

  Future<void> _restore() async {
    final pairs = await _preferences?.loadListMoments() ?? const [];
    _memory = ListMomentMemory.fromPairs(pairs);
    notifyListeners();
  }

  /// The list was opened again: something else may be worth saying.
  void reopen() {
    _openedWith = null;
    _chosen.clear();
    _fresh.clear();
    _read.clear();
    _shown.clear();
  }

  /// What to say over the open list as it is now; null on an ordinary day.
  ListMoment? get current {
    final memory = _memory;
    final type = _list.selectedType;
    final entries = _list.allEntries;
    if (memory == null || entries.isEmpty) return null;
    final now = _now();
    final today = ListMomentMemory.dayOf(now);
    if (_day != today) reopen();
    _day = today;
    final openedWith = _openedWith ??= memory;
    ListMoment? pick() => ListMoments.pick(
      entries,
      type: type,
      now: now,
      memory: openedWith,
      lovedFrom: ScoreScale.max * 0.9,
    );
    final isFresh = _list.hasLoadedType(type);
    if (!_chosen.containsKey(type)) {
      if (isFresh) _fresh.add(type);
      return _chosen[type] = pick();
    }
    final moment = _chosen[type];
    if (moment == null) return null;
    if (isFresh && _fresh.add(type)) {
      // What was said over a saved list may be old. Something new waits for
      // the next opening: nothing on screen moves for it.
      final now = pick();
      return _chosen[type] = now?.id == moment.id ? now : null;
    }
    return _chosen[type] = ListMoments.follow(moment, entries);
  }

  /// Whether [moment] comes on screen for the first time since the list opened.
  bool enters(ListMoment moment) => _shown.add(moment.id);

  /// [moment] was on screen long enough to be read.
  void markRead(ListMoment moment) {
    final memory = _memory;
    if (memory == null || !_read.add(moment.id)) return;
    _save(ListMoments.remember(moment, memory, _now()));
  }

  /// The viewer did what [moment] suggested.
  void markFollowed(ListMoment moment) {
    markRead(moment);
    final memory = _memory;
    if (memory == null || moment is! StoppedMoment) return;
    if (memory.ignored > 0) _save(memory.copyWith(ignored: 0));
  }

  /// [moment] is over and gives its place back to the line about the list.
  void leave(ListMoment moment) {
    markFollowed(moment);
    if (_chosen[_list.selectedType]?.id != moment.id) return;
    _chosen[_list.selectedType] = null;
    notifyListeners();
  }

  void _save(ListMomentMemory memory) {
    _memory = memory;
    unawaited(_preferences?.saveListMoments(memory.toPairs()));
  }
}
