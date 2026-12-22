import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/list_milestones.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';

export 'package:anix/domain/utils/list_milestones.dart';

/// Snapshot of a list's totals taken right before an edit; [check] after the
/// edit succeeds tells whether it reached a milestone worth celebrating.
/// Silent until the list for [type] has fully loaded, so a partial list never
/// fakes a crossing.
class ListMilestoneWatch {
  ListMilestoneWatch(this._viewModel, this._type)
    : _before = _viewModel.hasLoadedType(_type)
          ? ListTotals.of(_viewModel.entriesFor(_type))
          : null;

  final MyListViewModel _viewModel;
  final MediaType _type;
  final ListTotals? _before;

  ListMilestone? check() {
    final before = _before;
    if (before == null || !_viewModel.hasLoadedType(_type)) return null;
    return ListMilestone.crossed(
      before: before,
      after: ListTotals.of(_viewModel.entriesFor(_type)),
      type: _type,
    );
  }
}
