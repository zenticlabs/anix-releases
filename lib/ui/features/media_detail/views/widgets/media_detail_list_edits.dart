import 'dart:async';

import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What a title's page changes on the viewer's list, each with an undo that is
/// offered for a moment.
mixin MediaDetailListEdits<T extends StatefulWidget> on State<T> {
  MyListViewModel get myListViewModel;

  static const Duration _undoTime = Duration(milliseconds: 3500);

  /// Tells of changes in [entryOf] and [canUndo], for only what shows them to
  /// rebuild.
  late final Listenable listEdits = Listenable.merge([myListViewModel, _edits]);
  final _edits = _Edits();

  /// The episode the steps tapped get to, while they are saved one by one.
  int? _target;
  Future<void>? _stepping;

  /// The entry an undo goes back to, until it is saved.
  MediaListEntry? _undoing;
  bool _isAdding = false;

  /// The entry before the first of the edits that can be undone now; its
  /// `entry` is null when the title wasn't on the list.
  ({MediaListEntry? entry})? _before;
  bool get canUndo => _before != null;

  /// The taps since then, for an undo to take back.
  final List<Future<EntryEdit?>> _taps = [];

  /// Where the undo offered now begins, when steps from before it are still to
  /// be saved: those stay.
  int? _undoFrom;

  Timer? _undoTimer;

  /// [media]'s entry with what was tapped and is still to be saved.
  MediaListEntry? entryOf(Media media) {
    final entry = _undoing ?? myListViewModel.findEntry(media.id);
    return entry?.copyWith(progress: _target);
  }

  @override
  void dispose() {
    _undoTimer?.cancel();
    _edits.dispose();
    super.dispose();
  }

  void _offerUndo(MediaListEntry? previous) {
    if (!mounted) return;
    _undoTimer?.cancel();
    _undoTimer = Timer(_undoTime, _dropUndo);
    if (_before == null) {
      _before = (entry: previous);
      _undoFrom = _stepping == null ? null : previous?.progress;
    }
    _edits.tell();
  }

  void _dropUndo() {
    _undoTimer?.cancel();
    _before = null;
    _taps.clear();
    _edits.tell();
  }

  void _showError(Object error) {
    if (!mounted) return;
    showAppSnackBar(
      context,
      context.l10n.errorText(error),
      type: AppSnackBarType.error,
    );
  }

  Future<void> undoEdit(Media media) async {
    final before = _before;
    if (before == null) return;
    unawaited(HapticFeedback.selectionClick());
    _target = _stepping == null ? null : _undoFrom;
    final undoing = _undoing = before.entry;
    final taps = [..._taps];
    _dropUndo();
    try {
      if (before.entry != null) {
        await myListViewModel.takeBack(media.id, taps);
      } else if (myListViewModel.findEntry(media.id) case final added?) {
        await myListViewModel.deleteEntry(added);
      }
    } catch (e) {
      _showError(e);
    } finally {
      if (identical(_undoing, undoing)) _undoing = null;
      _edits.tell();
    }
  }

  /// Saves an edit of [entry] that shows at once.
  Future<void> _edit(MediaListEntry entry, Future<void> Function() save) async {
    _offerUndo(entry);
    final milestones = ListMilestoneWatch(myListViewModel, entry.media.type);
    try {
      await save();
      if (!mounted) return;
      _cheer(milestones);
    } catch (e) {
      _showError(e);
    }
    // A title added is taken out again all the same.
    if (_taps.isEmpty && _before?.entry != null) _dropUndo();
  }

  /// Waits for [tap] to be saved. What changed nothing has no undo.
  Future<EntryEdit?> _saveTap(Future<EntryEdit?> tap) async {
    _taps.add(tap);
    EntryEdit? edit;
    try {
      return edit = await tap;
    } finally {
      if (edit?.isEmpty ?? true) _taps.remove(tap);
    }
  }

  void _cheer(ListMilestoneWatch milestones) {
    if (milestones.check() case final milestone?) {
      showAppSnackBar(
        context,
        milestone.message(context.l10n),
        type: AppSnackBarType.success,
        pose: SuriPose.cheering,
      );
    }
  }

  /// One more episode or chapter than [entry], which is as [entryOf] has it.
  Future<void> stepEntry(MediaListEntry entry) async {
    if (!entry.canStep) return;
    unawaited(HapticFeedback.lightImpact());
    _target = entry.progress + 1;
    if (_stepping != null) return _offerUndo(entry);
    await (_stepping = _edit(entry, () => _saveSteps(entry)));
  }

  Future<void> _saveSteps(MediaListEntry saved) async {
    try {
      while (_target != null) {
        // An undo tapped meanwhile is saved first.
        final back = _undoing;
        final from = back != null && back.progress < saved.progress
            ? back
            : saved;
        if (from.progress >= _target!) break;
        final step = myListViewModel.incrementProgress(from);
        final canTakeBack =
            _before != null && from.progress >= (_undoFrom ?? 0);
        final edit = await (canTakeBack ? _saveTap(step) : step);
        // Changed elsewhere meanwhile, that is the last word.
        if (edit == null) _dropUndo();
        if (edit == null || edit.after.progress <= from.progress) break;
        saved = edit.after;
      }
    } finally {
      _target = null;
      _stepping = null;
      _edits.tell();
    }
  }

  Future<void> rateEntry(MediaListEntry entry, double score) =>
      score == entry.score
      ? Future.value()
      : _edit(entry, () => _saveTap(myListViewModel.changeScore(entry, score)));

  /// Moves [media] to a list, adding it when it isn't on any.
  Future<void> setStatus(Media media, MediaListStatus status) async {
    if (_isAdding) return;
    unawaited(HapticFeedback.lightImpact());
    // A step saved after it would take a paused title up again.
    if (_stepping case final steps?) await steps;
    final MediaListEntry entry;
    _isAdding = true;
    try {
      final known = await myListViewModel.entryOnList(media);
      if (known == null) {
        final milestones = ListMilestoneWatch(myListViewModel, media.type);
        await myListViewModel.saveEntry(
          mediaId: media.id,
          status: status,
          progress: status == MediaListStatus.completed
              ? media.totalUnits ?? 0
              : 0,
        );
        _offerUndo(null);
        if (mounted) _cheer(milestones);
        return;
      }
      entry = known;
    } catch (e) {
      return _showError(e);
    } finally {
      _isAdding = false;
    }
    if (entry.status == status) return;
    await _edit(
      entry,
      () => _saveTap(myListViewModel.changeStatus(entry, status)),
    );
  }
}

class _Edits extends ChangeNotifier with SafeChangeNotifier {
  void tell() => notifyListeners();
}
