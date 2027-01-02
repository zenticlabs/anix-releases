import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// What the viewer changed in a title of theirs, from [before] to [after]:
/// only the fields that differ, whatever the entry has become meanwhile.
class EntryEdit {
  const EntryEdit({required this.before, required this.after});

  final MediaListEntry before;
  final MediaListEntry after;

  MediaListStatus? get status => _changed((entry) => entry.status);
  int? get progress => _changed((entry) => entry.progress);
  int? get progressVolumes => _changed((entry) => entry.progressVolumes);
  double? get score => _changed((entry) => entry.score);
  int? get repeat => _changed((entry) => entry.repeat);

  /// Empty when they were taken out.
  String? get notes => _changed((entry) => entry.notes ?? '');
  bool? get isPrivate => _changed((entry) => entry.isPrivate);
  FuzzyDate? get startedAt => _changed((entry) => entry.startedAt);
  FuzzyDate? get completedAt => _changed((entry) => entry.completedAt);

  Map<String, double>? get advancedScores {
    final was = before.advancedScores, now = after.advancedScores;
    return {
          ...was.keys,
          ...now.keys,
        }.every((name) => (was[name] ?? 0) == (now[name] ?? 0))
        ? null
        : now;
  }

  bool get isEmpty =>
      status == null &&
      progress == null &&
      progressVolumes == null &&
      score == null &&
      repeat == null &&
      notes == null &&
      isPrivate == null &&
      startedAt == null &&
      completedAt == null &&
      advancedScores == null;

  EntryEdit get reversed => EntryEdit(before: after, after: before);

  /// Whether [entry] is still as this left it, in all it changed.
  bool isLastWordOn(MediaListEntry entry) =>
      EntryEdit(before: entry, after: applyTo(entry)).isEmpty;

  MediaListEntry applyTo(MediaListEntry entry) => entry.copyWith(
    status: status,
    progress: progress,
    progressVolumes: progressVolumes,
    score: score,
    repeat: repeat,
    notes: notes,
    isPrivate: isPrivate,
    startedAt: startedAt,
    completedAt: completedAt,
    advancedScores: advancedScores,
  );

  T? _changed<T extends Object>(T Function(MediaListEntry entry) read) {
    final now = read(after);
    return now == read(before) ? null : now;
  }
}
