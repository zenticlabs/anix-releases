import 'dart:async';
import 'dart:math';

import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/score_duel.dart';
import 'package:anix/domain/utils/score_steps.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/foundation.dart';

/// A title of the viewer's lists while its sheet is open. Every change shows at
/// once ([onChanged]); AniList gets them all together, as [pending], when the
/// sheet closes.
class TitleSheetViewModel extends ChangeNotifier with SafeChangeNotifier {
  TitleSheetViewModel({
    required MediaListEntry entry,
    required this._list,
    this._onChanged,
    FutureOr<List<String>> scoringCategories = const [],
    this._random,
  }) : _before = entry,
       _saved = entry,
       _entry = entry,
       _marked = entry.progress {
    switch (scoringCategories) {
      case final List<String> known:
        _categories = known;
      case final Future<List<String>> coming:
        _scoring = coming.then(_setScoring);
    }
  }

  final MyListViewModel _list;
  final ValueChanged<MediaListEntry>? _onChanged;
  final Random? _random;

  /// As it was when the sheet opened, for [undo].
  final MediaListEntry _before;

  /// What AniList has.
  MediaListEntry _saved;

  MediaListEntry _entry;
  MediaListEntry get entry => _entry;
  Media get media => _entry.media;

  /// The episode picked by hand, to go back to from "Completed".
  int _marked;
  FuzzyDate? _pickedStart;
  FuzzyDate? _pickedEnd;

  /// What the viewer scores by, when by parts.
  List<String> _categories = const [];
  List<String> get categories => _categories;

  /// How the viewer scores, while it is still to come.
  Future<void>? _scoring;
  late String _format = ScoreScale.format;
  ScoreSteps get steps => ScoreSteps(_format);

  ScorePeers? _peers;

  /// The other titles of the same type the viewer has scored.
  ScorePeers get peers => _peers ??= ScorePeers([
    for (final entry in _list.entriesFor(media.type))
      if (entry.mediaId != _entry.mediaId) entry,
  ], steps);

  bool get canCompare => ScoreDuel.canPlay(peers);

  /// A new game each time, with other titles.
  ScoreDuel newDuel() => ScoreDuel(peers, random: _random);

  bool get canUndo => !EntryEdit(before: _before, after: _entry).isEmpty;

  /// What AniList is still to be told.
  EntryEdit get pending => EntryEdit(before: _saved, after: _entry);

  /// Never a score in the wrong scale: [pending] waits for this.
  Future<void> get ready => _scoring ?? Future.value();

  void _setScoring(List<String> categories) {
    _scoring = null;
    _categories = categories;
    final before = ScoreSteps(_format);
    if (ScoreScale.format != _format) {
      _format = ScoreScale.format;
      _peers = null;
      // The one picked meanwhile was on the old scale.
      if (pending.score case final picked?) {
        _change(
          _entry.copyWith(score: steps.tidy(picked * steps.max / before.max)),
        );
      }
    }
    notifyListeners();
  }

  void _change(MediaListEntry next) {
    _entry = next;
    notifyListeners();
    _onChanged?.call(next);
  }

  void undo() {
    _marked = _before.progress;
    _pickedStart = _pickedEnd = null;
    _change(_before);
  }

  /// The last episode completes the title, and one less takes that back.
  void setProgress(int value) {
    final total = media.totalUnits;
    final progress = _marked = value.clamp(0, total ?? 9999);
    final isDone = total != null && progress >= total;
    _move(
      progress: progress,
      status: isDone
          ? MediaListStatus.completed
          : total == null || _entry.status != MediaListStatus.completed
          ? _entry.status
          : _before.status == MediaListStatus.completed
          ? MediaListStatus.current
          : _before.status,
    );
  }

  /// All of it is seen once completed, and seeing it again starts over.
  void setStatus(MediaListStatus status) {
    if (status == _entry.status) return;
    _move(
      status: status,
      progress: switch (status) {
        MediaListStatus.completed => media.totalUnits ?? _marked,
        MediaListStatus.repeating
            when _before.status == MediaListStatus.completed =>
          _marked == _before.progress ? 0 : _marked,
        _ => _marked,
      },
    );
  }

  /// Dates nobody picked follow what is done here: today for the first episode
  /// and for the end, and as they were when that is taken back.
  void _move({required MediaListStatus status, required int progress}) {
    final starts =
        _before.progress == 0 &&
        (progress > 0 || status == MediaListStatus.current) &&
        (progress != 0 || status != _before.status);
    final ends =
        status == MediaListStatus.completed && status != _before.status;
    FuzzyDate dateOf(FuzzyDate? picked, FuzzyDate before, bool isToday) =>
        picked ??
        (before.isEmpty && isToday
            ? FuzzyDate.fromDateTime(DateTime.now())
            : before);
    _change(
      _entry.copyWith(
        status: status,
        progress: progress,
        startedAt: dateOf(_pickedStart, _before.startedAt, starts),
        completedAt: dateOf(_pickedEnd, _before.completedAt, ends),
      ),
    );
  }

  void setVolumes(int value) => _change(
    _entry.copyWith(progressVolumes: value.clamp(0, media.volumes ?? 9999)),
  );

  void setScore(double score) {
    final tidy = steps.tidy(score);
    if (tidy != _entry.score) _change(_entry.copyWith(score: tidy));
  }

  /// A category's score; the overall one follows their average.
  void setCategoryScore(String category, double score) {
    final scores = {
      for (final name in _categories) name: _entry.advancedScores[name] ?? 0.0,
      category: steps.tidy(score),
    };
    final overall = AdvancedScoring.overall(scores.values, _format);
    _change(
      _entry.copyWith(
        advancedScores: scores,
        score: overall > 0 ? overall : null,
      ),
    );
  }

  void setRepeat(int value) =>
      _change(_entry.copyWith(repeat: value.clamp(0, 99)));

  void setNotes(String notes) => _change(_entry.copyWith(notes: notes.trim()));

  void setPrivate(bool isPrivate) =>
      _change(_entry.copyWith(isPrivate: isPrivate));

  void setStartedAt(FuzzyDate date) =>
      _change(_entry.copyWith(startedAt: _pickedStart = date));

  void setCompletedAt(FuzzyDate date) =>
      _change(_entry.copyWith(completedAt: _pickedEnd = date));

  /// Saves what there is while the sheet stays open: the app is going to the
  /// background and may not come back. A refusal waits for the sheet to close.
  Future<void> saveNow() async {
    if (_scoring != null) return;
    final edit = pending;
    if (edit.isEmpty) return;
    _saved = edit.after;
    try {
      await _list.saveEdit(edit, categories: _categories);
    } catch (_) {
      _saved = edit.before;
    }
  }
}
