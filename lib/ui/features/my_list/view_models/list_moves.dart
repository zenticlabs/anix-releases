import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/list_time.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/foundation.dart';

/// What a tap on a row's button does over time: the episodes marked one by
/// one with an undo that takes them back the same way, and the titles that
/// finish or start and leave for another list.
class ListMoves extends ChangeNotifier with SafeChangeNotifier {
  ListMoves(this.list) {
    _open = _shown;
    list.addListener(_onList);
  }

  final MyListViewModel list;

  static const undoTime = Duration(milliseconds: 3200);

  /// How long the row is as it was, without its undo, before it moves.
  static const restTime = Duration(milliseconds: 260);

  /// How long the X stays in the button before it flies.
  static const crossTime = Duration(milliseconds: 950);
  static const crossFlight = Duration(milliseconds: 560);
  static const coverFlight = Duration(milliseconds: 620);

  /// How long the title's sheet takes to get out of the way.
  static const sheetTime = Duration(milliseconds: 280);

  /// How long a row takes to go and close.
  static const closeTime = Duration(milliseconds: 460);

  /// The episode the undo of each title goes down to.
  final Map<int, int> _floors = {};

  /// What was tapped on each title since its undo last came up, for it to be
  /// taken back.
  final Map<int, List<Future<EntryEdit?>>> _taps = {};
  final Map<int, ListMove> _moves = {};
  final Map<int, List<Timer>> _timers = {};

  /// The episode each title being saved is to get to: taps on it, and on its
  /// undo, go on being counted meanwhile.
  final Map<int, int> _targets = {};

  /// How many times what was changed is to take its place in the list's order:
  /// once nothing can be undone anymore, never from under the finger.
  int get rounds => _rounds;
  int _rounds = 0;
  bool _isOrderDue = false;

  void _settleOrder() {
    if (!_isOrderDue || _floors.isNotEmpty || _moves.isNotEmpty) return;
    _isOrderDue = false;
    _placed = _newest;
    _rounds++;
  }

  /// The last change the order knows of.
  int _placed = 0;
  int get _newest => list.allEntries.fold(
    0,
    (newest, entry) => math.max(newest, entry.updatedAt),
  );

  /// Back from another page: what was changed there takes its place too.
  void catchUp() {
    if (_newest <= _placed) return;
    _isOrderDue = true;
    _settleOrder();
    notifyListeners();
  }

  final _launches = StreamController<ListMove>.broadcast(sync: true);
  final _landings = StreamController<ListMove>.broadcast(sync: true);

  /// Titles that take off, and those that reach the other list's tab.
  Stream<ListMove> get launches => _launches.stream;
  Stream<ListMove> get landings => _landings.stream;

  ListMove? moveOf(int mediaId) => _moves[mediaId];

  /// The titles on their way out, for the list to keep them in place.
  Iterable<MediaListEntry> get leaving => [
    for (final move in _moves.values)
      if (move.isLeaving) move.inRow,
  ];

  bool canUndo(int mediaId) => _floors.containsKey(mediaId);

  /// The title open in its sheet, as it is there.
  MediaListEntry? _draft;

  /// Its row follows the sheet at once, still in its list; null once it closes
  /// with nothing changed.
  void preview(MediaListEntry? draft) {
    _draft = draft;
    notifyListeners();
  }

  /// [entry] with what is still waiting to be saved.
  MediaListEntry shown(MediaListEntry entry) {
    if (_draft case final draft? when draft.mediaId == entry.mediaId) {
      return entry.copyWith(
        progress: draft.progress,
        progressVolumes: draft.progressVolumes,
        score: draft.score,
        notes: draft.notes,
      );
    }
    final target = _targets[entry.mediaId];
    return target == null ? entry : entry.copyWith(progress: target);
  }

  /// How many titles [status]'s tab says it has: one that is still on its way
  /// counts where it comes from.
  int countFor(MediaListStatus? status) {
    var count = list.countForStatus(status);
    if (status == null) return count;
    for (final move in _moves.values) {
      if (move.hasLanded || !move.isLeaving) continue;
      final known = list.findEntry(move.entry.mediaId);
      // Not yet told to the list: it still counts it where it was.
      if (known == null || known.status == move.before.status) continue;
      if (_tabOf(move.before) == status) count++;
      if (_tabOf(move.entry) == status) count--;
    }
    return count;
  }

  /// The part of All that shows [entry]: its undo, or its X, is still in the
  /// one it comes from.
  MediaListStatus partOf(MediaListEntry entry) =>
      _tabOf(_moves[entry.mediaId]?.before ?? entry);

  static MediaListStatus _tabOf(MediaListEntry entry) =>
      entry.status == MediaListStatus.repeating
      ? MediaListStatus.current
      : entry.status;

  /// Marks one more episode. The last one finishes the title, whose
  /// X then flies unless the screen is to be kept [still]. Fails when AniList
  /// refuses it, with everything put back. One whose row is not of the list on
  /// screen never [leaves] it.
  Future<ListMilestone?> step(
    MediaListEntry entry, {
    bool leaves = true,
    bool still = false,
  }) async {
    final id = entry.mediaId;
    _draft = null;
    final current = list.findEntry(id) ?? entry;
    final now = shown(current);
    if (_moves.containsKey(id) || !now.canStep) return null;
    if (now.media.airedEpisodes != null && ListTime.unitsLeft(now) == 0) {
      return null;
    }
    final isSaving = _targets.containsKey(id);
    if (!isSaving && !canUndo(id)) _taps.remove(id);
    _floors.putIfAbsent(id, () => now.progress);
    _armUndo(id);
    final total = current.media.totalUnits;
    final isLast = total != null && now.progress + 1 >= total;
    if (isLast) _finish(current, total, leaves: leaves, still: still);
    _targets[id] = now.progress + 1;
    notifyListeners();
    if (isSaving) return null;
    final watch = ListMilestoneWatch(list, current.media.type);
    try {
      await _save(id, current);
      return watch.check();
    } catch (_) {
      _drop(id);
      _forgetUndo(id);
      rethrow;
    }
  }

  /// Takes the title from [saved] to its target, wherever the taps move it
  /// meanwhile.
  Future<void> _save(int id, MediaListEntry saved) async {
    final taps = _taps[id] ??= [];
    try {
      while (_targets[id] != null) {
        final target = _targets[id]!;
        final before = saved.progress;
        if (before < target) {
          final tap = list.incrementProgress(saved);
          taps.add(tap);
          final edit = await tap;
          if (edit == null) _letGo(id);
          if (edit == null || edit.after.progress <= before) break;
          saved = edit.after;
        } else if (before > target && taps.isNotEmpty) {
          final left = math.max(0, taps.length - (before - target));
          final undone = taps.sublist(left);
          taps.length = left;
          final back = await list.takeBack(id, undone);
          if (back == null || back.progress >= before) break;
          saved = back;
        } else {
          break;
        }
      }
    } finally {
      _targets.remove(id);
      notifyListeners();
    }
  }

  /// Takes back the last episode marked on [mediaId], down to the one it was
  /// at when its undo came up, or its start.
  Future<void> undo(int mediaId) async {
    final floor = _floors[mediaId];
    if (floor == null) return;
    final current = list.findEntry(mediaId);
    if (_moves.containsKey(mediaId) || current == null) {
      _drop(mediaId);
      _forgetUndo(mediaId);
      notifyListeners();
      await list.takeBack(mediaId, _taps.remove(mediaId) ?? const []);
      return;
    }
    final isFirst = shown(current).progress - 1 <= floor;
    isFirst ? _forgetUndo(mediaId) : _armUndo(mediaId);
    try {
      await takeBackLast(mediaId);
    } catch (_) {
      _forgetUndo(mediaId);
      notifyListeners();
      rethrow;
    }
  }

  /// Takes back the last episode marked, also while it is being saved and once
  /// it finished the title, which comes back.
  Future<void> takeBackLast(int mediaId) async {
    final current = list.findEntry(mediaId);
    if (current == null) return;
    final isSaving = _targets.containsKey(mediaId);
    _targets[mediaId] = shown(current).progress - 1;
    _settleOrder();
    notifyListeners();
    if (!isSaving) await _save(mediaId, current);
  }

  /// Starts or picks up a title, which leaves for the first tab once its undo
  /// is over, unless its row is not one that [leaves].
  Future<void> start(
    MediaListEntry entry, {
    bool leaves = true,
    bool still = false,
  }) async {
    final id = entry.mediaId;
    if (_moves.containsKey(id)) return;
    _floors[id] = entry.progress;
    _moves[id] = ListMove(
      before: entry,
      entry: entry.copyWith(status: MediaListStatus.current),
      isLeaving: leaves && _leavesList,
    );
    _after(id, undoTime, () {
      _forgetUndo(id);
      _leave(id, still: still, flight: coverFlight, closesAt: _startCloses);
    });
    notifyListeners();
    try {
      final tap = list.startEntry(entry);
      _taps[id] = [tap];
      if (await tap == null) _letGo(id);
    } catch (_) {
      _drop(id);
      _forgetUndo(id);
      notifyListeners();
      rethrow;
    }
  }

  /// Saves what was changed in a title's sheet, in one request. A title that
  /// no longer belongs in the list on screen flies to its own, unless its row
  /// is not one that [leaves].
  Future<ListMilestone?> edit(
    EntryEdit edit, {
    List<String> categories = const [],
    bool leaves = true,
    bool still = false,
  }) async {
    final id = edit.before.mediaId;
    if (edit.isEmpty) {
      preview(null);
      return null;
    }
    _forgetUndo(id);
    if (leaves && _leavesList && !_isOnScreen(edit.after.status)) {
      _takeOut(edit, still: still);
    }
    final watch = ListMilestoneWatch(list, edit.before.media.type);
    try {
      await list.saveEdit(edit, categories: categories);
      _isOrderDue = true;
      _settleOrder();
      return watch.check();
    } catch (_) {
      _drop(id);
      rethrow;
    } finally {
      if (_draft?.mediaId == id) _draft = null;
      notifyListeners();
    }
  }

  /// Watching has the titles seen again too.
  bool _isOnScreen(MediaListStatus status) =>
      status == list.selectedStatus ||
      status == MediaListStatus.repeating &&
          list.selectedStatus == MediaListStatus.current;

  void _takeOut(EntryEdit edit, {required bool still}) {
    final id = edit.before.mediaId;
    final move = _moves[id] = ListMove(
      before: edit.before,
      entry: edit.after,
      stage: ListMoveStage.held,
    );
    _after(id, sheetTime, () {
      if (!move.isFinish) {
        _leave(id, still: still, flight: coverFlight, closesAt: _startCloses);
        return;
      }
      _moves[id] = move.at(stage: ListMoveStage.waiting);
      _crossOut(id, still: still);
      notifyListeners();
    });
    notifyListeners();
  }

  /// Takes a title off the viewer's lists; its row, when it has one of its own
  /// ([closes]), goes once AniList agrees.
  Future<void> remove(MediaListEntry entry, {bool closes = true}) async {
    final id = entry.mediaId;
    _forgetUndo(id);
    if (closes) {
      _moves[id] = ListMove(
        before: entry,
        entry: entry,
        stage: ListMoveStage.held,
      );
    }
    preview(null);
    try {
      await list.deleteEntry(entry);
      if (closes) _close(id);
    } catch (_) {
      _drop(id);
      notifyListeners();
      rethrow;
    }
  }

  static const _startCloses = Duration(milliseconds: 260);

  /// The row follows its X only once that has arrived.
  static const _finishCloses = Duration(milliseconds: 870);

  /// Titles go to another list only where the list on screen is one status.
  bool get _leavesList =>
      list.customList == null && list.selectedStatus != null;

  void _finish(
    MediaListEntry current,
    int total, {
    required bool leaves,
    required bool still,
  }) {
    final id = current.mediaId;
    _moves[id] = ListMove(
      // Its undo takes back only the last one.
      before: current.copyWith(progress: total - 1),
      entry: current.copyWith(
        progress: total,
        status: MediaListStatus.completed,
      ),
      isLeaving: leaves && _leavesList,
    );
    _forgetUndo(id);
    _crossOut(id, still: still);
  }

  void _crossOut(int id, {required bool still}) => _after(
    id,
    crossTime,
    () =>
        _leave(id, still: still, flight: crossFlight, closesAt: _finishCloses),
  );

  void _leave(
    int id, {
    required bool still,
    required Duration flight,
    required Duration closesAt,
  }) {
    final move = _moves[id];
    if (move == null) return;
    if (!move.isLeaving) {
      _drop(id);
      notifyListeners();
      return;
    }
    if (still) {
      _land(id);
      _close(id);
      return;
    }
    final flying = _moves[id] = move.at(stage: ListMoveStage.flying);
    _launches.add(flying);
    _after(id, flight, () => _land(id));
    _after(id, closesAt, () => _close(id));
    notifyListeners();
  }

  void _land(int id) {
    final move = _moves[id];
    if (move == null) return;
    final landed = _moves[id] = move.at(hasLanded: true);
    _landings.add(landed);
    notifyListeners();
  }

  void _close(int id) {
    final move = _moves[id];
    if (move == null) return;
    _moves[id] = move.at(stage: ListMoveStage.closing);
    _after(id, closeTime, () {
      _drop(id);
      notifyListeners();
    });
    notifyListeners();
  }

  void _after(int id, Duration time, VoidCallback then) =>
      (_timers[id] ??= []).add(Timer(time, then));

  void _drop(int id) {
    for (final timer in _timers.remove(id) ?? const <Timer>[]) {
      timer.cancel();
    }
    _moves.remove(id);
    _settleOrder();
  }

  final Map<int, Timer> _undoTimers = {};
  Timer? _rest;

  void _armUndo(int id) {
    _undoTimers.remove(id)?.cancel();
    _undoTimers[id] = Timer(undoTime, () {
      _isOrderDue = true;
      _forgetUndo(id);
      notifyListeners();
      _rest?.cancel();
      _rest = Timer(restTime, () {
        _settleOrder();
        notifyListeners();
      });
    });
  }

  /// Something else changed the title, and that is the last word: its row shows
  /// it, with nothing to undo.
  void _letGo(int id) {
    _drop(id);
    _forgetUndo(id);
    notifyListeners();
  }

  void _forgetUndo(int id) {
    _undoTimers.remove(id)?.cancel();
    _floors.remove(id);
  }

  /// The list on screen.
  (MediaType, MediaListStatus?, String?) get _shown =>
      (list.selectedType, list.selectedStatus, list.customList);
  late (MediaType, MediaListStatus?, String?) _open;

  /// Another list opened: what was on its way out of this one is there.
  void _onList() {
    if (_open == _shown) return;
    _open = _shown;
    _settle();
    notifyListeners();
  }

  void _settle() {
    [..._moves.keys].forEach(_drop);
    [..._floors.keys].forEach(_forgetUndo);
    _rest?.cancel();
    _isOrderDue = false;
  }

  @override
  void dispose() {
    list.removeListener(_onList);
    _settle();
    unawaited(_launches.close());
    unawaited(_landings.close());
    super.dispose();
  }
}
