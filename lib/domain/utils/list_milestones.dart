import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// What a milestone counts: finished titles, or episodes/chapters consumed.
enum ListMilestoneKind { completed, units }

/// Completed titles and consumed units (episodes or chapters) of one list.
class ListTotals {
  const ListTotals({required this.completed, required this.units});

  factory ListTotals.of(Iterable<MediaListEntry> entries) {
    var completed = 0;
    var units = 0;
    for (final entry in entries) {
      if (entry.status == MediaListStatus.completed) completed++;
      units += entry.progress;
    }
    return ListTotals(completed: completed, units: units);
  }

  final int completed;
  final int units;
}

/// A round number the user's list just reached.
class ListMilestone {
  const ListMilestone({
    required this.kind,
    required this.value,
    required this.type,
  });

  final ListMilestoneKind kind;
  final int value;
  final MediaType type;

  static const _completedSteps = [10, 25, 50, 100, 150, 200, 250, 300, 400];
  static const _unitSteps = [100, 250, 500, 1000, 2500, 5000, 7500];

  /// Highest milestone at or below [count] for [kind]; 0 when none.
  static int _reached(ListMilestoneKind kind, int count) {
    final steps = kind == ListMilestoneKind.completed
        ? _completedSteps
        : _unitSteps;
    if (count > steps.last) {
      // Past the table: every 250 titles / 5000 units.
      final every = kind == ListMilestoneKind.completed ? 250 : 5000;
      final rounded = (count ~/ every) * every;
      return rounded > steps.last ? rounded : steps.last;
    }
    var reached = 0;
    for (final step in steps) {
      if (count >= step) reached = step;
    }
    return reached;
  }

  /// The milestone crossed between [before] and [after], if any. A finished
  /// title wins over a unit count when one edit crosses both.
  static ListMilestone? crossed({
    required ListTotals before,
    required ListTotals after,
    required MediaType type,
  }) {
    for (final (kind, from, to) in [
      (ListMilestoneKind.completed, before.completed, after.completed),
      (ListMilestoneKind.units, before.units, after.units),
    ]) {
      if (to <= from) continue;
      final reached = _reached(kind, to);
      if (reached > _reached(kind, from)) {
        return ListMilestone(kind: kind, value: reached, type: type);
      }
    }
    return null;
  }
}
