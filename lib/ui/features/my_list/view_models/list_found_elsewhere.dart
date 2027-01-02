import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';

/// The titles found in one of the lists that are not open.
typedef FoundGroup = ({MediaListStatus status, List<int> ids});

/// Looks in the viewer's other lists for what a search did not find in the
/// open one. What was found stays under the list it was found in while the
/// search is the same: a title started there does not run from the finger.
class ListFoundElsewhere {
  Object? _key;
  List<FoundGroup> _groups = const [];

  /// Looks again next time.
  void forget() {
    _key = null;
    _groups = const [];
  }

  /// Empty when the open list has something of its own to show, and when no
  /// list has it. Filters come first: they may be what hides it.
  List<FoundGroup> search(
    MyListViewModel list,
    Iterable<MediaListStatus?> statuses,
  ) {
    final query = list.filterQuery.trim();
    if (query.isEmpty || list.hasActiveFilters) {
      forget();
      return _groups;
    }
    final key = (
      list.selectedType,
      list.selectedStatus,
      list.customList,
      query,
    );
    if (key == _key && _groups.isNotEmpty) return _groups;
    _key = key;
    return _groups = list.matchingEntries.isNotEmpty
        ? const []
        : _look(list, statuses, query);
  }

  static List<FoundGroup> _look(
    MyListViewModel list,
    Iterable<MediaListStatus?> statuses,
    String query,
  ) {
    final seen = <int>{};
    final groups = <FoundGroup>[];
    for (final status in statuses.nonNulls) {
      final ids = [
        for (final entry in MediaListQuery.sort(
          MediaListQuery.entriesForStatus(list.allEntries, status).where(
            (entry) => MediaListQuery.matchesFilters(
              entry,
              quickFilter: ListQuickFilter.all,
              searchQuery: query,
            ),
          ),
          by: ListSortOption.updated,
          ascending: false,
        ))
          if (seen.add(entry.mediaId)) entry.mediaId,
      ];
      if (ids.isNotEmpty) groups.add((status: status, ids: ids));
    }
    return groups;
  }
}
