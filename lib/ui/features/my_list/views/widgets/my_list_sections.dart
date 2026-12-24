import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';

/// Entries shown together, under their [title] when the list is split;
/// [byAiringDay] lists them as an agenda of their next episodes.
typedef MyListSection = ({
  String? title,
  List<MediaListEntry> entries,
  bool byAiringDay,
});

/// What can be watched or started now, then what is still to come, under its
/// own title.
List<MyListSection> myListSections(
  AppLocalizations l10n,
  MyListViewModel vm,
  List<MediaListEntry> entries,
) {
  if (!vm.isSplit) {
    return [(title: null, entries: entries, byAiringDay: false)];
  }
  final isPlanning = vm.selectedStatus == MediaListStatus.planning;
  return [
    (
      title: null,
      entries: entries.where((e) => !vm.isToCome(e)).toList(),
      byAiringDay: false,
    ),
    (
      title: isPlanning ? l10n.sectionUnreleased : l10n.sectionCaughtUp,
      entries: entries.where(vm.isToCome).toList(),
      byAiringDay: !isPlanning,
    ),
  ].where((section) => section.entries.isNotEmpty).toList();
}
