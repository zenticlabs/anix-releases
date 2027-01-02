import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter/foundation.dart';

/// Where a title that goes to another list is on its way.
enum ListMoveStage {
  /// Still in its row, which doesn't tell yet: the sheet that changed it is
  /// closing.
  held,

  /// Still in its row: its X has just come up, or its start can be undone.
  waiting,

  /// Flying to the other list's tab.
  flying,

  /// The row closes behind it.
  closing,
}

/// A title on its way from the list on screen to another one.
@immutable
class ListMove {
  const ListMove({
    required this.before,
    required this.entry,
    this.stage = ListMoveStage.waiting,
    this.hasLanded = false,
    this.isLeaving = true,
  });

  /// The title as it was.
  final MediaListEntry before;

  /// The title as its row shows it.
  final MediaListEntry entry;
  final ListMoveStage stage;

  /// The other list's tab counts it.
  final bool hasLanded;

  /// False where every status is together: the row stays and only changes.
  final bool isLeaving;

  /// What stands in the list on screen meanwhile.
  MediaListEntry get inRow => stage == ListMoveStage.held
      ? entry.copyWith(status: before.status)
      : entry;

  bool get isFinish => entry.status == MediaListStatus.completed;

  ListMove at({ListMoveStage? stage, bool? hasLanded}) => ListMove(
    before: before,
    entry: entry,
    stage: stage ?? this.stage,
    hasLanded: hasLanded ?? this.hasLanded,
    isLeaving: isLeaving,
  );
}
